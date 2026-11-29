package com.nodoom.no_doom

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import kotlin.math.ceil

/**
 * Battery-optimized persistent foreground service keeping Focus Lock active
 * and enforcing exact Break Pass / 5-min Notification Grace / Pomodoro expiry.
 *
 * - Zero periodic wakeups when the screen is off.
 * - Event-driven via FocusAccessibilityService when switching apps.
 * - Adaptive foreground polling only when a restricted app is actively open
 *   or an active countdown is running, with deduplicated notification updates.
 */
class FocusMonitorService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private var isScreenInteractive: Boolean = true
    private var lastNotifKey: String? = null

    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                Intent.ACTION_SCREEN_OFF -> {
                    isScreenInteractive = false
                    handler.removeCallbacks(tickRunnable)
                    handler.removeCallbacks(exactExpiryRunnable)
                }
                Intent.ACTION_SCREEN_ON, Intent.ACTION_USER_PRESENT -> {
                    isScreenInteractive = true
                    handleMonitorTick()
                }
            }
        }
    }

    private val tickRunnable = object : Runnable {
        override fun run() {
            handleMonitorTick()
        }
    }
    private val exactExpiryRunnable = Runnable {
        handleMonitorTick()
    }

    override fun onCreate() {
        super.onCreate()
        isRunning = true
        val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager
        isScreenInteractive = pm?.isInteractive ?: true
        ensureChannel()
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(screenReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(screenReceiver, filter)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        isRunning = true
        val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager
        isScreenInteractive = pm?.isInteractive ?: true

        val (notification, notifKey) = buildNotificationWithKey()
        lastNotifKey = notifKey
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }

        if (isScreenInteractive) {
            handleMonitorTick()
        }
        return START_STICKY
    }

    private fun scheduleExactExpiry() {
        handler.removeCallbacks(exactExpiryRunnable)
        if (!isScreenInteractive) return
        val rules = FocusRulesStore.snapshot(this)
        val now = System.currentTimeMillis()
        val nextUnlockExpiry = rules.activeUnlockEntries(now).firstOrNull()?.second
        val pauseExpiry = if (rules.isEffectivelyPaused(now) && rules.pausedUntilEpochMs > now) {
            rules.pausedUntilEpochMs
        } else {
            null
        }
        val pomodoroExpiry = if (rules.isPomodoroActive(now)) rules.pomodoroEndsAtMs else null
        val earliest = listOfNotNull(nextUnlockExpiry, pauseExpiry, pomodoroExpiry).minOrNull() ?: return
        val delayMs = (earliest - now + 60L).coerceAtLeast(250L)
        handler.postDelayed(exactExpiryRunnable, delayMs)
    }

    private fun handleMonitorTick() {
        handler.removeCallbacks(tickRunnable)
        FocusRulesStore.clearExpiredPauseIfNeeded(this)
        FocusRulesStore.pruneExpiredUnlocks(this)
        val rules = FocusRulesStore.snapshot(this)
        val now = System.currentTimeMillis()

        var fgRestrictedOpen = false
        var nearLimit = false

        if (isScreenInteractive && !rules.isEffectivelyPaused(now)) {
            val fgPkg = UsageStatsTracker.getCurrentForegroundPackage(this)
            if (fgPkg != null &&
                fgPkg != packageName &&
                rules.isRestricted(fgPkg)
            ) {
                fgRestrictedOpen = true
                if (!rules.isUnlockedNow(fgPkg, now)) {
                    val effectiveUsed =
                        (UsageStatsTracker.getTodayUsageMinutes(this, fgPkg) - rules.offsetFor(fgPkg))
                            .coerceAtLeast(0)
                    val limit = rules.limitFor(fgPkg)
                    val shouldLock = rules.isPipDead ||
                        rules.isPomodoroActive(now) ||
                        (limit > 0 && effectiveUsed >= limit)
                    if (shouldLock) {
                        FocusAccessibilityService.launchLockScreen(this, fgPkg)
                    } else if (limit > 0 && (limit - effectiveUsed) <= 2) {
                        nearLimit = true
                    }
                }
            }
        }

        val (notification, notifKey) = buildNotificationWithKey()
        if (notifKey != lastNotifKey) {
            lastNotifKey = notifKey
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.notify(NOTIFICATION_ID, notification)
        }
        scheduleExactExpiry()

        // Adaptive polling: 0ms when screen is off or idle with Accessibility active.
        if (isScreenInteractive) {
            val hasActiveCountdown = rules.activeUnlockEntries(now).isNotEmpty() ||
                rules.isEffectivelyPaused(now) ||
                rules.isPomodoroActive(now)
            val nextDelayMs: Long? = when {
                nearLimit -> 5_000L
                fgRestrictedOpen -> 15_000L
                hasActiveCountdown -> 30_000L
                !FocusAccessibilityService.isEnabled(this) -> 10_000L
                else -> null
            }
            if (nextDelayMs != null) {
                handler.postDelayed(tickRunnable, nextDelayMs)
            }
        }
    }

    private fun buildNotificationWithKey(): Pair<Notification, String> {
        val rules = FocusRulesStore.snapshot(this)
        val now = System.currentTimeMillis()
        val activeUnlocks = rules.activeUnlockEntries(now)

        val title: String
        val body: String
        if (rules.isEffectivelyPaused(now)) {
            if (rules.pausedUntilEpochMs > now) {
                val minsLeft = ceil((rules.pausedUntilEpochMs - now) / 60_000.0).toInt().coerceAtLeast(1)
                title = "Focus Lock paused · ${minsLeft}m left"
                body = "Daily 15-min grace pause active. Pookie is napping."
            } else {
                title = "Focus Lock is paused"
                body = "Tap to resume protecting your selected apps."
            }
        } else if (activeUnlocks.isNotEmpty()) {
            val (pkg, expiresAt) = activeUnlocks.first()
            val appName = rules.appNames[pkg] ?: pkg
            val minsLeft = ceil((expiresAt - now) / 60_000.0).toInt().coerceAtLeast(1)
            if (rules.isNotificationGrace(pkg)) {
                title = "Reply Grace · $appName"
                body = "${minsLeft}m left to reply before Focus Lock re-applies."
            } else {
                title = "Break Pass · $appName"
                body = "${minsLeft}m remaining before Focus Lock re-applies."
            }
        } else if (rules.isPomodoroActive(now)) {
            val minsLeft = ceil((rules.pomodoroEndsAtMs - now) / 60_000.0).toInt().coerceAtLeast(1)
            title = "Focus Session · ${minsLeft}m left"
            body = "Pookie is focusing with you. Restricted apps stay locked."
        } else if (rules.isPipDead) {
            title = "Pookie fainted · Apps locked"
            body = "Revive Pookie in No Doom to unlock your apps."
        } else {
            val count = rules.restrictedLimits.size
            title = "Focus Lock active"
            body = "Protecting $count ${if (count == 1) "app" else "apps"} · Messages stay available."
        }

        val tapIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("nodoom_route", "/dashboard")
        }
        val pendingIntent = PendingIntent.getActivity(
            this,
            NOTIFICATION_ID,
            tapIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        val notification = builder
            .setSmallIcon(R.drawable.ic_pookie_status)
            .setColor(0xFF1B6B4A.toInt())
            .setContentTitle(title)
            .setContentText(body)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(pendingIntent)
            .build()
        return notification to "$title|$body"
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (manager.getNotificationChannel(CHANNEL_ID) == null) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    "Focus Lock Protection",
                    NotificationManager.IMPORTANCE_LOW,
                ).apply {
                    description = "Shows when Focus Lock is protecting your selected apps or counting down a Break Pass."
                    setShowBadge(false)
                }
                manager.createNotificationChannel(channel)
            }
        }
    }

    override fun onDestroy() {
        isRunning = false
        handler.removeCallbacks(tickRunnable)
        handler.removeCallbacks(exactExpiryRunnable)
        try {
            unregisterReceiver(screenReceiver)
        } catch (_: Exception) {
            // Receiver already unregistered
        }
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        private const val CHANNEL_ID = "nodoom_focus_monitor"
        private const val NOTIFICATION_ID = 5501

        @Volatile
        var isRunning: Boolean = false
            private set

        fun start(context: Context) {
            val intent = Intent(context, FocusMonitorService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun refresh(context: Context) {
            if (isRunning) {
                start(context)
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, FocusMonitorService::class.java))
        }
    }
}

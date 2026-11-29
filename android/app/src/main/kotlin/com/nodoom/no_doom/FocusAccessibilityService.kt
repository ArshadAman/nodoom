package com.nodoom.no_doom

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.text.TextUtils
import android.view.accessibility.AccessibilityEvent

/**
 * Package-only foreground detector (canRetrieveWindowContent="false").
 *
 * Strictly inspects ONLY event.packageName on TYPE_WINDOW_STATE_CHANGED.
 * Never reads screen text, messages, notifications, passwords, or clicks buttons.
 */
class FocusAccessibilityService : AccessibilityService() {

    private var lastLockedPackage: String? = null
    private var lastLockLaunchMs: Long = 0L
    private var cachedLauncherPkg: String? = null
    private var lastWindowPackage: String? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingLockRunnable: Runnable? = null

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        cachedLauncherPkg = resolveDefaultLauncherPackage()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            return
        }

        val pkg = event.packageName?.toString() ?: return
        if (pkg == "com.android.systemui" || isCurrentImePackage(pkg)) {
            return
        }
        lastWindowPackage = pkg
        if (pkg == packageName || pkg == cachedLauncherPkg) {
            pendingLockRunnable?.let { mainHandler.removeCallbacks(it) }
            pendingLockRunnable = null
            if (pkg == cachedLauncherPkg) {
                lastSharedLockedPkg = null
            }
            return
        }

        // O(1) lock-free snapshot check — unselected apps (WhatsApp, Phone, UPI, Maps) exit immediately.
        FocusRulesStore.clearExpiredPauseIfNeeded(this)
        val rules = FocusRulesStore.snapshot(this)
        if (rules.isEffectivelyPaused() || !rules.isRestricted(pkg)) {
            return
        }

        if (rules.isUnlockedNow(pkg)) {
            return
        }

        val limitMinutes = rules.limitFor(pkg)
        val pomodoroActive = rules.isPomodoroActive()
        if (!rules.isPipDead && !pomodoroActive && limitMinutes <= 0) return

        val rawUsedMinutes = UsageStatsTracker.getTodayUsageMinutes(this, pkg)
        val effectiveUsed = (rawUsedMinutes - rules.offsetFor(pkg)).coerceAtLeast(0)
        // Ensure FocusMonitorService wakes up to track ongoing foreground time while inside a limited app.
        if (rules.monitoringEnabled && !FocusMonitorService.isRunning) {
            FocusMonitorService.start(this)
        }
        if (rules.isPipDead || pomodoroActive || effectiveUsed >= limitMinutes) {
            if (rules.notificationGraceEnabled &&
                !rules.isPipDead &&
                !pomodoroActive &&
                FocusRulesStore.hasQualifyingNotification(pkg)
            ) {
                // 180ms race guard so REASON_CLICK wins if OS delivers window event slightly earlier
                pendingLockRunnable?.let { mainHandler.removeCallbacks(it) }
                val check = Runnable {
                    if (lastWindowPackage != pkg) return@Runnable
                    val fresh = FocusRulesStore.snapshot(this)
                    if (!fresh.isEffectivelyPaused() && !fresh.isUnlockedNow(pkg)) {
                        launchLockScreen(this, pkg)
                    }
                }
                pendingLockRunnable = check
                mainHandler.postDelayed(check, 180L)
            } else {
                launchLockScreen(this, pkg)
            }
        }
    }

    fun launchLockScreen(targetPackage: String) {
        launchLockScreen(this, targetPackage)
    }

    override fun onInterrupt() {
        // No-op
    }

    override fun onDestroy() {
        if (instance === this) {
            instance = null
        }
        super.onDestroy()
    }

    private fun resolveDefaultLauncherPackage(): String? {
        val homeIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        val resolveInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.resolveActivity(homeIntent, PackageManager.ResolveInfoFlags.of(0L))
        } else {
            @Suppress("DEPRECATION")
            packageManager.resolveActivity(homeIntent, 0)
        }
        return resolveInfo?.activityInfo?.packageName
    }

    private fun isCurrentImePackage(pkg: String): Boolean {
        val ime = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.DEFAULT_INPUT_METHOD,
        ) ?: return false
        return ime.startsWith("$pkg/")
    }

    companion object {
        @Volatile
        var instance: FocusAccessibilityService? = null
            private set

        @Volatile
        private var lastSharedLockedPkg: String? = null
        @Volatile
        private var lastSharedLockMs: Long = 0L

        fun launchLockScreen(context: Context, targetPackage: String) {
            val now = System.currentTimeMillis()
            if (targetPackage == lastSharedLockedPkg && (now - lastSharedLockMs) < 1500L) {
                return
            }
            lastSharedLockedPkg = targetPackage
            lastSharedLockMs = now

            val route = "/lock/${Uri.encode(targetPackage)}"
            val lockIntent = Intent(context.applicationContext, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra("nodoom_route", route)
            }
            context.applicationContext.startActivity(lockIntent)
        }

        fun isEnabled(context: Context): Boolean {
            val expected = "${context.packageName}/${FocusAccessibilityService::class.java.name}"
            val enabledServices = Settings.Secure.getString(
                context.contentResolver,
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
            ) ?: return false

            val splitter = TextUtils.SimpleStringSplitter(':')
            splitter.setString(enabledServices)
            while (splitter.hasNext()) {
                if (splitter.next().equals(expected, ignoreCase = true)) {
                    return true
                }
            }
            return false
        }
    }
}

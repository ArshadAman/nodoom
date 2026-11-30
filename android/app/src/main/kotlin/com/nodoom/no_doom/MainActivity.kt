package com.nodoom.no_doom

import android.Manifest
import android.annotation.SuppressLint
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "com.nodoom.app/focus"
    private val notificationRequestCode = 7001
    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingDeepLinkRoute: String? = null
    private var methodChannel: MethodChannel? = null

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val route = intent.getStringExtra("nodoom_route")
        if (!route.isNullOrBlank()) {
            pendingDeepLinkRoute = route
            mainHandler.post {
                methodChannel?.invokeMethod("onDeepLink", route)
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingDeepLinkRoute = intent?.getStringExtra("nodoom_route")

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        methodChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInstalledLaunchableApps" -> {
                    executor.execute {
                        try {
                            val apps = AppCatalogProvider.getInstalledLaunchableApps(applicationContext)
                            mainHandler.post { result.success(apps) }
                        } catch (e: Exception) {
                            mainHandler.post {
                                result.error("APP_QUERY_FAILED", e.message, null)
                            }
                        }
                    }
                }

                "hasUsageAccess" -> {
                    result.success(UsageStatsTracker.hasUsageAccess(applicationContext))
                }

                "requestUsageAccess" -> {
                    val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    }
                    startActivity(intent)
                    result.success(true)
                }

                "isAccessibilityEnabled" -> {
                    result.success(FocusAccessibilityService.isEnabled(applicationContext))
                }

                "requestAccessibilityAccess" -> {
                    val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    }
                    startActivity(intent)
                    result.success(true)
                }

                "isNotificationAccessEnabled" -> {
                    result.success(FocusNotificationListenerService.isEnabled(applicationContext))
                }

                "requestNotificationAccess" -> {
                    val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    }
                    startActivity(intent)
                    result.success(true)
                }

                "isIgnoringBatteryOptimizations" -> {
                    val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager
                    val ignoring = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        pm?.isIgnoringBatteryOptimizations(packageName) == true
                    } else {
                        true
                    }
                    result.success(ignoring)
                }

                "requestIgnoreBatteryOptimizations" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        try {
                            @SuppressLint("BatteryLife")
                            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                                data = Uri.parse("package:$packageName")
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(intent)
                        } catch (_: Exception) {
                            val fallback = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(fallback)
                        }
                    }
                    result.success(true)
                }

                "getDeviceManufacturer" -> {
                    result.success(Build.MANUFACTURER ?: "")
                }

                "openOemBackgroundSettings" -> {
                    val opened = openOemAutoStartOrAppInfo()
                    result.success(opened)
                }

                "playCalmSound" -> {
                    val type = call.argument<String>("type") ?: "pookie_chirp"
                    CalmAudioEngine.playChime(type)
                    result.success(true)
                }

                "startAmbientSound" -> {
                    val soundscape = call.argument<String>("soundscape") ?: "rain"
                    CalmAudioEngine.startAmbient(soundscape)
                    result.success(true)
                }

                "stopAmbientSound" -> {
                    CalmAudioEngine.stopAmbient()
                    result.success(true)
                }

                "getTodayUsage" -> {
                    val pkg = call.argument<String>("packageName") ?: ""
                    if (pkg.isEmpty()) {
                        result.success(0)
                    } else {
                        executor.execute {
                            val mins = UsageStatsTracker.getTodayUsageMinutes(applicationContext, pkg)
                            mainHandler.post { result.success(mins) }
                        }
                    }
                }

                "syncFocusRules" -> {
                    val rawLimits = call.argument<Map<String, Int>>("limits") ?: emptyMap()
                    val rawNames = call.argument<Map<String, String>>("names") ?: emptyMap()
                    val paused = call.argument<Boolean>("paused") ?: false
                    val pausedUntilMs = call.argument<Number>("pausedUntilMs")?.toLong() ?: 0L
                    val rawOffsets = call.argument<Map<String, Int>>("offsets") ?: emptyMap()
                    val offsetsDateKey = call.argument<String>("offsetsDateKey") ?: ""
                    val notifGrace = call.argument<Boolean>("notificationGraceEnabled") ?: true
                    val isPipDead = call.argument<Boolean>("isPipDead") ?: false
                    val pomodoroEndsAtMs = call.argument<Number>("pomodoroEndsAtMs")?.toLong() ?: 0L
                    val pomodoroBreakEndsAtMs = call.argument<Number>("pomodoroBreakEndsAtMs")?.toLong() ?: 0L
                    FocusRulesStore.syncRules(
                        applicationContext,
                        restrictedLimits = rawLimits,
                        appNames = rawNames,
                        focusLockPaused = paused,
                        pausedUntilEpochMs = pausedUntilMs,
                        enforcementOffsets = rawOffsets,
                        offsetsDateKey = offsetsDateKey,
                        notificationGraceEnabled = notifGrace,
                        isPipDead = isPipDead,
                        pomodoroEndsAtMs = pomodoroEndsAtMs,
                        pomodoroBreakEndsAtMs = pomodoroBreakEndsAtMs,
                    )
                    if (FocusMonitorService.isRunning) {
                        FocusMonitorService.start(applicationContext)
                    }
                    result.success(true)
                }

                "startFocusMonitoring" -> {
                    FocusRulesStore.setMonitoringEnabled(applicationContext, true)
                    FocusMonitorService.start(applicationContext)
                    result.success(true)
                }

                "stopFocusMonitoring" -> {
                    FocusRulesStore.setMonitoringEnabled(applicationContext, false)
                    FocusMonitorService.stop(applicationContext)
                    result.success(true)
                }

                "isMonitoringRunning" -> {
                    result.success(FocusMonitorService.isRunning)
                }

                "unlockAppForDuration" -> {
                    val pkg = call.argument<String>("packageName") ?: ""
                    val mins = call.argument<Int>("durationMinutes") ?: 15
                    if (pkg.isNotEmpty()) {
                        val expiresAt = System.currentTimeMillis() + mins * 60_000L
                        FocusRulesStore.setUnlockExpiry(applicationContext, pkg, expiresAt)
                        if (FocusMonitorService.isRunning) {
                            FocusMonitorService.start(applicationContext)
                        }
                    }
                    result.success(true)
                }

                "goToDeviceHome" -> {
                    val homeIntent = Intent(Intent.ACTION_MAIN).apply {
                        addCategory(Intent.CATEGORY_HOME)
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    }
                    startActivity(homeIntent)
                    result.success(true)
                }

                "updateHomeWidget" -> {
                    val score = call.argument<Int>("focusScore") ?: 100
                    val vitality = call.argument<Int>("vitality") ?: score
                    val savedLine = call.argument<String>("savedLine")
                        ?: "Pookie is protecting your focus"
                    val spendLine = call.argument<String>("spendLine")
                        ?: "0 Break Passes used · ₹0 today"
                    NoDoomWidgetProvider.saveSnapshotAndRefresh(
                        applicationContext,
                        score,
                        vitality,
                        savedLine,
                        spendLine,
                    )
                    result.success(true)
                }

                "requestNotificationPermission" -> {
                    if (LocalNotificationManager.hasNotificationPermission(this)) {
                        result.success(true)
                    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        pendingPermissionResult = result
                        requestPermissions(
                            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                            notificationRequestCode,
                        )
                    } else {
                        result.success(true)
                    }
                }

                "triggerSpendNotification" -> {
                    val title = call.argument<String>("title")
                        ?: "Pookie Focus Insight"
                    val body = call.argument<String>("body")
                        ?: "Check how your Break Passes were spent today."
                    val route = call.argument<String>("route") ?: "/weekly-report"
                    val shown = LocalNotificationManager.showLocalInsight(
                        applicationContext,
                        notificationId = 8001,
                        title = title,
                        body = body,
                        route = route,
                    )
                    result.success(shown)
                }

                "scheduleEveningRecap" -> {
                    val hour = call.argument<Int>("hour") ?: 20
                    val minute = call.argument<Int>("minute") ?: 30
                    LocalNotificationManager.scheduleDailyEveningRecap(
                        applicationContext,
                        hour,
                        minute,
                    )
                    result.success(true)
                }

                "cancelEveningRecap" -> {
                    LocalNotificationManager.cancelScheduledRecap(applicationContext)
                    result.success(true)
                }

                "updateStatusBarPet" -> {
                    val title = call.argument<String>("title") ?: "Pookie · 100% HP"
                    val body = call.argument<String>("body") ?: "0m scrolled"
                    val vitality = call.argument<Int>("vitality") ?: 100
                    val stage = call.argument<String>("stage") ?: "healthy"
                    val shown = LocalNotificationManager.showOngoingPetStatus(
                        applicationContext,
                        title = title,
                        body = body,
                        vitalityPercent = vitality,
                        stage = stage,
                    )
                    result.success(shown)
                }

                "hideStatusBarPet" -> {
                    LocalNotificationManager.hideOngoingPetStatus(applicationContext)
                    result.success(true)
                }

                "consumeInitialRoute" -> {
                    val route = pendingDeepLinkRoute
                    pendingDeepLinkRoute = null
                    result.success(route)
                }

                "openExternalUrl" -> {
                    val url = call.argument<String>("url")
                    if (url.isNullOrBlank()) {
                        result.success(false)
                    } else {
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (requestCode == notificationRequestCode) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    private fun openOemAutoStartOrAppInfo(): Boolean {
        val candidates = listOf(
            ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"),
            ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"),
            ComponentName("com.coloros.safecenter", "com.coloros.safecenter.startupapp.StartupAppListActivity"),
            ComponentName("com.oplus.safecenter", "com.oplus.safecenter.permission.startup.StartupAppListActivity"),
            ComponentName("com.oppo.safe", "com.oppo.safe.permission.startup.StartupAppListActivity"),
            ComponentName("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity"),
            ComponentName("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"),
            ComponentName("com.oneplus.security", "com.oneplus.security.chainlaunch.view.ChainLaunchAppListActivity"),
            ComponentName("com.samsung.android.lool", "com.samsung.android.sm.battery.ui.BatteryActivity"),
        )
        for (cn in candidates) {
            val oemIntent = Intent().apply {
                component = cn
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
            if (oemIntent.resolveActivity(packageManager) != null) {
                try {
                    startActivity(oemIntent)
                    return true
                } catch (_: Exception) {
                    // Try next candidate or fall back to App Info
                }
            }
        }
        val appInfo = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.parse("package:$packageName")
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(appInfo)
        return true
    }

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }
}

package com.nodoom.no_doom

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.os.Build
import android.os.Process
import java.util.Calendar

/**
 * Calculates accurate daily foreground usage since local midnight using UsageStatsManager.queryEvents.
 *
 * Handles multi-Activity transitions within the same app (e.g. Instagram Feed -> Reels -> DM)
 * by tracking active Activity classes and cross-app foreground handoffs, so an old Activity's
 * PAUSED/STOPPED event never prematurely stops the timer while another Activity of the same app
 * is still in the foreground.
 */
object UsageStatsTracker {

    fun hasUsageAccess(context: Context): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName,
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    fun getTodayUsageMinutes(context: Context, packageName: String): Int {
        if (!hasUsageAccess(context)) return 0

        val nowMs = System.currentTimeMillis()
        val midnightMs = startOfLocalDayMs()
        val queryStartMs = midnightMs - 2 * 60 * 60 * 1000L

        val manager =
            context.getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager
                ?: return 0

        val events = manager.queryEvents(queryStartMs, nowMs) ?: return 0
        val event = UsageEvents.Event()

        var activeStartMs: Long? = null
        val activeClasses = HashSet<String>()
        var totalMs = 0L

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val pkg = event.packageName ?: continue
            val type = event.eventType

            if (pkg == packageName) {
                val cls = event.className ?: ""
                if (isForegroundEvent(type)) {
                    activeClasses.add(cls)
                    if (activeStartMs == null) {
                        activeStartMs = maxOf(event.timeStamp, midnightMs)
                    }
                } else if (isBackgroundEvent(type)) {
                    activeClasses.remove(cls)
                    if (activeClasses.isEmpty()) {
                        val start = activeStartMs
                        if (start != null) {
                            val end = maxOf(event.timeStamp, midnightMs)
                            if (end > start) {
                                totalMs += (end - start)
                            }
                            activeStartMs = null
                        }
                    }
                }
            } else if (isForegroundEvent(type) && !isTransientSystemPackage(pkg)) {
                // Another real app moved to foreground — close any open session for target package.
                val start = activeStartMs
                if (start != null) {
                    val end = maxOf(event.timeStamp, midnightMs)
                    if (end > start) {
                        totalMs += (end - start)
                    }
                    activeStartMs = null
                }
                activeClasses.clear()
            }
        }

        // If still in foreground right now, count up to nowMs
        activeStartMs?.let { start ->
            if (nowMs > start) {
                totalMs += (nowMs - start)
            }
        }

        return (totalMs / 60_000L).toInt().coerceIn(0, 1440)
    }

    fun getCurrentForegroundPackage(context: Context): String? {
        if (!hasUsageAccess(context)) return null
        val nowMs = System.currentTimeMillis()
        val manager =
            context.getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager
                ?: return null

        // Look back up to local midnight - 2h so long single-Activity sessions (>5m) are still detected.
        val queryStartMs = startOfLocalDayMs() - 2 * 60 * 60 * 1000L
        val events = manager.queryEvents(queryStartMs, nowMs) ?: return null
        val event = UsageEvents.Event()
        var latestPkg: String? = null
        var latestTs = 0L

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val pkg = event.packageName ?: continue
            if (isForegroundEvent(event.eventType) &&
                !isTransientSystemPackage(pkg) &&
                event.timeStamp >= latestTs
            ) {
                latestTs = event.timeStamp
                latestPkg = pkg
            }
        }
        return latestPkg
    }

    private fun isTransientSystemPackage(pkg: String): Boolean {
        return pkg == "com.android.systemui" ||
            pkg == "android" ||
            pkg == "com.google.android.permissioncontroller" ||
            pkg == "com.android.permissioncontroller"
    }

    private fun isForegroundEvent(eventType: Int): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            eventType == UsageEvents.Event.ACTIVITY_RESUMED
        } else {
            @Suppress("DEPRECATION")
            eventType == UsageEvents.Event.MOVE_TO_FOREGROUND
        }
    }

    private fun isBackgroundEvent(eventType: Int): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            eventType == UsageEvents.Event.ACTIVITY_PAUSED ||
                eventType == UsageEvents.Event.ACTIVITY_STOPPED
        } else {
            @Suppress("DEPRECATION")
            eventType == UsageEvents.Event.MOVE_TO_BACKGROUND
        }
    }

    private fun startOfLocalDayMs(): Long {
        return Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
    }
}

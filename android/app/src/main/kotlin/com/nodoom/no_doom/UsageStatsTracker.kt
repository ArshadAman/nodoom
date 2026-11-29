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
 * Queries 2 hours prior to local midnight to properly capture sessions that started before 00:00
 * and clamps their start time to midnight.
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
        var totalMs = 0L

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.packageName != packageName) continue

            val type = event.eventType
            if (isForegroundEvent(type)) {
                if (activeStartMs == null) {
                    activeStartMs = maxOf(event.timeStamp, midnightMs)
                }
            } else if (isBackgroundEvent(type)) {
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

        val events = manager.queryEvents(nowMs - 5 * 60 * 1000L, nowMs) ?: return null
        val event = UsageEvents.Event()
        var latestPkg: String? = null
        var latestTs = 0L

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (isForegroundEvent(event.eventType) && event.timeStamp >= latestTs) {
                latestTs = event.timeStamp
                latestPkg = event.packageName
            }
        }
        return latestPkg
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

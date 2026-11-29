package com.nodoom.no_doom

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Restores FocusMonitorService after device reboot when monitoring was enabled.
 */
class BootCompletedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != Intent.ACTION_BOOT_COMPLETED) return
        val rules = FocusRulesStore.snapshot(context)
        if (rules.monitoringEnabled && rules.restrictedLimits.isNotEmpty()) {
            FocusMonitorService.start(context)
        }
    }
}

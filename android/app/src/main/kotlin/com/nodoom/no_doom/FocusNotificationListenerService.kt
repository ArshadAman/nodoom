package com.nodoom.no_doom

import android.app.Notification
import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import androidx.core.app.NotificationManagerCompat

/**
 * Metadata-only NotificationListenerService.
 *
 * Inspects ONLY packageName, category, flags, template, and REASON_CLICK to grant
 * a 5-minute reply grace window when the user taps a message/social notification
 * of a restricted app. Never reads notification titles, text, or message bodies.
 */
class FocusNotificationListenerService : NotificationListenerService() {

    override fun onListenerConnected() {
        super.onListenerConnected()
        seedActiveQualifyingPackages()
    }

    override fun onListenerDisconnected() {
        super.onListenerDisconnected()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                requestRebind(ComponentName(this, FocusNotificationListenerService::class.java))
            } catch (_: Exception) {
                // Ignore if OS is tearing down listener
            }
        }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null) return
        if (isQualifyingNotification(sbn)) {
            FocusRulesStore.markQualifyingNotification(sbn.packageName, true)
        }
    }

    override fun onNotificationRemoved(
        sbn: StatusBarNotification?,
        rankingMap: RankingMap?,
        reason: Int,
    ) {
        if (sbn == null) return
        val pkg = sbn.packageName ?: return

        if (reason == REASON_CLICK && isQualifyingNotification(sbn)) {
            FocusRulesStore.grantNotificationGrace(
                applicationContext,
                packageName = pkg,
                durationMinutes = 5,
            )
            if (FocusMonitorService.isRunning) {
                FocusMonitorService.refresh(applicationContext)
            }
        }

        // Re-evaluate whether this package still has any qualifying active notifications.
        val stillActive = try {
            activeNotifications?.any { it.packageName == pkg && isQualifyingNotification(it) } ?: false
        } catch (_: SecurityException) {
            false
        }
        FocusRulesStore.markQualifyingNotification(pkg, stillActive)
    }

    private fun seedActiveQualifyingPackages() {
        try {
            val active = activeNotifications ?: return
            val pkgs = active
                .filter { isQualifyingNotification(it) }
                .mapNotNull { it.packageName }
                .toSet()
            FocusRulesStore.setQualifyingNotificationPackages(pkgs)
        } catch (_: SecurityException) {
            // Listener not yet bound or permission revoked
        }
    }

    private fun isQualifyingNotification(sbn: StatusBarNotification): Boolean {
        val pkg = sbn.packageName ?: return false
        val rules = FocusRulesStore.snapshot(this)
        if (!rules.notificationGraceEnabled || !rules.isRestricted(pkg)) {
            return false
        }

        val notif = sbn.notification ?: return false
        val flags = notif.flags
        if ((flags and Notification.FLAG_ONGOING_EVENT) != 0 ||
            (flags and Notification.FLAG_FOREGROUND_SERVICE) != 0 ||
            (flags and Notification.FLAG_NO_CLEAR) != 0
        ) {
            return false
        }

        val category = notif.category
        if (category == Notification.CATEGORY_PROGRESS ||
            category == Notification.CATEGORY_PROMO ||
            category == Notification.CATEGORY_RECOMMENDATION ||
            category == Notification.CATEGORY_STATUS ||
            category == Notification.CATEGORY_SERVICE
        ) {
            return false
        }

        val template = notif.extras?.getString(Notification.EXTRA_TEMPLATE)
        val isMessagingTemplate = template == "android.app.Notification\$MessagingStyle"
        val isQualifyingCategory = category == Notification.CATEGORY_MESSAGE ||
            category == Notification.CATEGORY_SOCIAL ||
            category == Notification.CATEGORY_CALL

        return isQualifyingCategory || isMessagingTemplate
    }

    companion object {
        fun isEnabled(context: Context): Boolean {
            return NotificationManagerCompat
                .getEnabledListenerPackages(context)
                .contains(context.packageName)
        }
    }
}

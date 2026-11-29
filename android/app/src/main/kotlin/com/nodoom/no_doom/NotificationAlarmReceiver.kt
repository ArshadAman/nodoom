package com.nodoom.no_doom

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Triggered locally by Android AlarmManager (no Firebase / no backend).
 * Reminds the user of today's Break Pass spend and saved focus time.
 */
class NotificationAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val (savedLine, spendLine) =
            LocalNotificationManager.getLatestSpendSummaryForAlarm(context)

        LocalNotificationManager.showLocalInsight(
            context = context,
            notificationId = 9001,
            title = "Pookie’s Evening Recap",
            body = "$spendLine · $savedLine. Tap to review your limits.",
            route = "/weekly-report",
        )
    }
}

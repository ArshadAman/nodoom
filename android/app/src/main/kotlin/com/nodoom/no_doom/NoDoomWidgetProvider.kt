package com.nodoom.no_doom

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/**
 * Native Android Home Screen Widget displaying Pookie, Today's Focus Score,
 * minutes saved, and Break Pass unlock spend. Tapping opens No Doom directly.
 */
class NoDoomWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidgetInstance(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "nodoom_widget_prefs"

        fun saveSnapshotAndRefresh(
            context: Context,
            focusScore: Int,
            vitality: Int,
            savedLine: String,
            spendLine: String,
        ) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putInt("focusScore", focusScore)
                .putInt("vitality", vitality)
                .putString("savedLine", savedLine)
                .putString("spendLine", spendLine)
                .apply()

            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, NoDoomWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            for (id in ids) {
                updateWidgetInstance(context, manager, id)
            }
        }

        private fun updateWidgetInstance(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val score = prefs.getInt("focusScore", 100)
            val vitality = prefs.getInt("vitality", score)
            val savedLine = prefs.getString("savedLine", "Pookie is protecting your focus")
                ?: "Pookie is protecting your focus"
            val spendLine = prefs.getString("spendLine", "0 Break Passes used · ₹0 today")
                ?: "0 Break Passes used · ₹0 today"

            val views = RemoteViews(context.packageName, R.layout.widget_no_doom).apply {
                setTextViewText(R.id.widget_score, "Score $score")
                setTextViewText(R.id.widget_saved, savedLine)
                setTextViewText(R.id.widget_spend, spendLine)
                setProgressBar(R.id.widget_hp_bar, 100, vitality.coerceIn(0, 100), false)

                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                    putExtra("nodoom_route", "/weekly-report")
                }
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)

                val focusIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                    putExtra("nodoom_route", "/pomodoro?autostart=25")
                }
                val focusPendingIntent = PendingIntent.getActivity(
                    context,
                    1,
                    focusIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                setOnClickPendingIntent(R.id.widget_focus_btn, focusPendingIntent)
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}

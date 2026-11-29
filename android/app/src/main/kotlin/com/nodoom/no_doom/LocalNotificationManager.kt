package com.nodoom.no_doom

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.os.Build
import java.util.Calendar

/**
 * 100% app-internal local notification engine.
 * Zero backend, zero Firebase, zero external network triggers.
 */
object LocalNotificationManager {
    private const val CHANNEL_ID = "nodoom_focus_insights"
    private const val CHANNEL_NAME = "Pookie Focus & Spend Insights"
    private const val STATUS_CHANNEL_ID = "nodoom_status_bar_pet"
    private const val STATUS_CHANNEL_NAME = "Pookie Status Bar Companion"
    private const val STATUS_NOTIFICATION_ID = 7777
    private const val PREFS_NAME = "nodoom_widget_prefs"
    private const val EVENING_ALARM_REQUEST_CODE = 4201

    fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (manager.getNotificationChannel(CHANNEL_ID) == null) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    CHANNEL_NAME,
                    NotificationManager.IMPORTANCE_DEFAULT,
                ).apply {
                    description =
                        "Local reminders from Pookie showing Break Pass spend and health alerts."
                }
                manager.createNotificationChannel(channel)
            }
            if (manager.getNotificationChannel(STATUS_CHANNEL_ID) == null) {
                val statusChannel = NotificationChannel(
                    STATUS_CHANNEL_ID,
                    STATUS_CHANNEL_NAME,
                    NotificationManager.IMPORTANCE_LOW,
                ).apply {
                    description =
                        "Persistent status bar companion showing Pookie's live health and screen time."
                    setShowBadge(false)
                }
                manager.createNotificationChannel(statusChannel)
            }
        }
    }

    fun hasNotificationPermission(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return true
        return context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
    }

    fun showLocalInsight(
        context: Context,
        notificationId: Int,
        title: String,
        body: String,
        route: String = "/weekly-report",
    ): Boolean {
        if (!hasNotificationPermission(context)) return false
        ensureChannel(context)

        val tapIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("nodoom_route", route)
        }
        val pendingIntent = PendingIntent.getActivity(
            context,
            notificationId,
            tapIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }

        val notification = builder
            .setSmallIcon(R.drawable.ic_pookie_status)
            .setLargeIcon(renderPookieBitmap(context))
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)
            .build()

        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(notificationId, notification)
        return true
    }

    fun showOngoingPetStatus(
        context: Context,
        title: String,
        body: String,
        vitalityPercent: Int,
        stage: String = "healthy",
    ): Boolean {
        if (!hasNotificationPermission(context)) return false
        ensureChannel(context)

        val tapIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("nodoom_route", "/dashboard")
        }
        val pendingIntent = PendingIntent.getActivity(
            context,
            STATUS_NOTIFICATION_ID,
            tapIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val spendIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("nodoom_route", "/weekly-report")
        }
        val spendPending = PendingIntent.getActivity(
            context,
            STATUS_NOTIFICATION_ID + 1,
            spendIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val accentColor = if (stage == "dying" || stage == "dead") {
            0xFFD96B2B.toInt()
        } else {
            0xFF1B6B4A.toInt()
        }

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, STATUS_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }

        builder
            .setSmallIcon(R.drawable.ic_pookie_status)
            .setLargeIcon(renderPookieBitmap(context, stage))
            .setColor(accentColor)
            .setContentTitle(title)
            .setContentText(body)
            .setProgress(100, vitalityPercent.coerceIn(0, 100), false)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(pendingIntent)
            .addAction(
                Notification.Action.Builder(
                    null,
                    "Spend",
                    spendPending,
                ).build(),
            )

        if (stage == "dying" || stage == "dead") {
            val healIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("nodoom_route", "/break-passes")
            }
            val healPending = PendingIntent.getActivity(
                context,
                STATUS_NOTIFICATION_ID + 2,
                healIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val healLabel = if (stage == "dead") "Revive ₹29" else "Cure ₹10"
            builder.addAction(
                Notification.Action.Builder(null, healLabel, healPending).build(),
            )
        }

        val notification = builder.build()

        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(STATUS_NOTIFICATION_ID, notification)
        return true
    }

    fun hideOngoingPetStatus(context: Context) {
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(STATUS_NOTIFICATION_ID)
    }

    fun scheduleDailyEveningRecap(
        context: Context,
        hour: Int,
        minute: Int,
    ) {
        val alarmManager =
            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, NotificationAlarmReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            EVENING_ALARM_REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val calendar = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, hour)
            set(Calendar.MINUTE, minute)
            set(Calendar.SECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) {
                add(Calendar.DAY_OF_YEAR, 1)
            }
        }

        alarmManager.setInexactRepeating(
            AlarmManager.RTC_WAKEUP,
            calendar.timeInMillis,
            AlarmManager.INTERVAL_DAY,
            pendingIntent,
        )
    }

    fun cancelScheduledRecap(context: Context) {
        val alarmManager =
            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, NotificationAlarmReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            EVENING_ALARM_REQUEST_CODE,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
        if (pendingIntent != null) {
            alarmManager.cancel(pendingIntent)
        }
    }

    private fun renderPookieBitmap(context: Context, stage: String = "healthy"): Bitmap {
        val s = 128f
        val bitmap = Bitmap.createBitmap(s.toInt(), s.toInt(), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val cx = s * 0.5f
        val cy = s * 0.58f

        val bodyColor = when (stage) {
            "dead" -> 0xFF7A827E.toInt()
            "dying" -> 0xFFD96B2B.toInt()
            else -> 0xFF1B6B4A.toInt()
        }
        val leafColor = when (stage) {
            "dead" -> 0xFF8C9490.toInt()
            "dying" -> 0xFFC9821E.toInt()
            else -> 0xFF22A06B.toInt()
        }

        // Sprout stem + leaves
        val stemPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
            color = 0xFF134E36.toInt()
            style = android.graphics.Paint.Style.STROKE
            strokeWidth = 5f
            strokeCap = android.graphics.Paint.Cap.ROUND
        }
        canvas.drawLine(cx, s * 0.34f, cx, s * 0.21f, stemPaint)
        val leafPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
            color = leafColor
        }
        canvas.drawOval(cx - 20f, s * 0.14f, cx, s * 0.24f, leafPaint)
        canvas.drawOval(cx, s * 0.14f, cx + 20f, s * 0.24f, leafPaint)

        // Body
        val bodyPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
            color = bodyColor
        }
        canvas.drawOval(cx - 38f, cy - 34f, cx + 38f, cy + 36f, bodyPaint)

        // Eyes
        val whitePaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
            color = 0xFFFFFFFF.toInt()
        }
        val inkPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
            color = 0xFF12211A.toInt()
        }
        val strokeWhite = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
            color = 0xFFFFFFFF.toInt()
            style = android.graphics.Paint.Style.STROKE
            strokeWidth = 4.5f
            strokeCap = android.graphics.Paint.Cap.ROUND
        }
        val eyeY = cy - 6f
        if (stage == "dead") {
            for (sign in listOf(-1f, 1f)) {
                val ex = cx + sign * 15f
                canvas.drawLine(ex - 5f, eyeY - 5f, ex + 5f, eyeY + 5f, strokeWhite)
                canvas.drawLine(ex + 5f, eyeY - 5f, ex - 5f, eyeY + 5f, strokeWhite)
            }
            // Halo
            val haloPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
                color = 0xFFC9821E.toInt()
                style = android.graphics.Paint.Style.STROKE
                strokeWidth = 4f
            }
            canvas.drawOval(cx - 22f, 6f, cx + 22f, 18f, haloPaint)
        } else {
            for (sign in listOf(-1f, 1f)) {
                val ex = cx + sign * 15f
                canvas.drawCircle(ex, eyeY, 8f, whitePaint)
                canvas.drawCircle(ex, eyeY, 4.5f, inkPaint)
            }
            if (stage == "dying") {
                val glassPaint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
                    color = 0xFFE5D29A.toInt()
                    style = android.graphics.Paint.Style.STROKE
                    strokeWidth = 3f
                }
                canvas.drawCircle(cx - 15f, eyeY, 11f, glassPaint)
                canvas.drawCircle(cx + 15f, eyeY, 11f, glassPaint)
            }
        }
        return bitmap
    }

    fun getLatestSpendSummaryForAlarm(context: Context): Pair<String, String> {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val savedLine = prefs.getString("savedLine", "Pookie is holding your focus boundaries")
            ?: "Pookie is holding your focus boundaries"
        val spendLine = prefs.getString("spendLine", "0 Break Passes used · ₹0 today")
            ?: "0 Break Passes used · ₹0 today"
        return savedLine to spendLine
    }
}

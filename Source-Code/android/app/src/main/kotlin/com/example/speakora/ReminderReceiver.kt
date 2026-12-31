package com.example.speakora

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(EXTRA_ID, 101)
        val title = intent.getStringExtra(EXTRA_TITLE) ?: "SPEAKORA Reminder"
        val body = intent.getStringExtra(EXTRA_BODY)
            ?: "Time for your daily English pronunciation practice!"

        showNotification(context, id, title, body)
    }

    companion object {
        const val CHANNEL_ID = "speakora_reminders"
        const val EXTRA_ID = "speakora_notif_id"
        const val EXTRA_TITLE = "speakora_notif_title"
        const val EXTRA_BODY = "speakora_notif_body"

        fun ensureChannel(context: Context) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val manager = context.getSystemService(Context.NOTIFICATION_SERVICE)
                    as NotificationManager
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    "SPEAKORA Daily Reminders",
                    NotificationManager.IMPORTANCE_DEFAULT,
                ).apply {
                    description = "Daily vocabulary and learning practice reminders"
                }
                manager.createNotificationChannel(channel)
            }
        }

        fun showNotification(
            context: Context,
            id: Int,
            title: String,
            body: String,
        ) {
            ensureChannel(context)
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            val contentIntent = PendingIntent.getActivity(
                context,
                id,
                launchIntent,
                pendingFlags,
            )

            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context)
            }

            val notification = builder
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setContentIntent(contentIntent)
                .setAutoCancel(true)
                .build()

            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE)
                as NotificationManager
            manager.notify(id, notification)
        }
    }
}

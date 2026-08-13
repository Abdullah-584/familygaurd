package com.familyguard.child_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

class NotificationHandler(private val context: Context) {
    companion object {
        const val CHANNEL_RESTRICTIONS = "familyguard_restrictions"
        const val CHANNEL_GENERAL = "familyguard_general"
        const val CHANNEL_SYNC = "familyguard_sync"
    }

    fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channels = listOf(
                NotificationChannel(
                    CHANNEL_RESTRICTIONS,
                    "App Restrictions",
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    description = "Alerts when apps are restricted"
                },
                NotificationChannel(
                    CHANNEL_GENERAL,
                    "FamilyGuard Updates",
                    NotificationManager.IMPORTANCE_DEFAULT
                ).apply {
                    description = "General FamilyGuard notifications"
                },
                NotificationChannel(
                    CHANNEL_SYNC,
                    "Sync Status",
                    NotificationManager.IMPORTANCE_LOW
                ).apply {
                    description = "Background sync notifications"
                }
            )

            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            channels.forEach { manager.createNotificationChannel(it) }
        }
    }

    fun showRestrictionNotification(appName: String) {
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
        val pendingIntent = PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notification = NotificationCompat.Builder(context, CHANNEL_RESTRICTIONS)
            .setSmallIcon(android.R.drawable.ic_dialog_alert)
            .setContentTitle("App Restricted")
            .setContentText("$appName is currently restricted by your parent.")
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)
            .build()

        try {
            NotificationManagerCompat.from(context).notify(1001, notification)
        } catch (e: SecurityException) {
            // Notification permission not granted
        }
    }

    fun showSyncNotification(message: String) {
        val notification = NotificationCompat.Builder(context, CHANNEL_SYNC)
            .setSmallIcon(android.R.drawable.ic_menu_rotate)
            .setContentTitle("FamilyGuard")
            .setContentText(message)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setAutoCancel(true)
            .build()

        try {
            NotificationManagerCompat.from(context).notify(1002, notification)
        } catch (e: SecurityException) {
            // Notification permission not granted
        }
    }
}

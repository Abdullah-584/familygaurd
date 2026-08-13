package com.familyguard.child_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            // Reschedule the periodic sync after reboot
            FamilyGuardWorker.schedule(context)
            // Show notification that FamilyGuard is active
            val notificationHandler = NotificationHandler(context)
            notificationHandler.createNotificationChannels()
            notificationHandler.showSyncNotification("FamilyGuard is running")
        }
    }
}

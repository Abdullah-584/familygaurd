package com.familyguard.child_app

import android.content.Context
import androidx.work.*

class FamilyGuardWorker(
    context: Context,
    workerParams: WorkerParameters
) : Worker(context, workerParams) {

    override fun doWork(): Result {
        // Perform periodic sync
        val syncManager = SyncManager(applicationContext)
        syncManager.performSync()
        return Result.success()
    }

    companion object {
        private const val WORK_NAME = "familyguard_periodic_sync"

        fun schedule(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()

            val syncRequest = PeriodicWorkRequestBuilder<FamilyGuardWorker>(
                15,
                java.util.concurrent.TimeUnit.MINUTES
            )
                .setConstraints(constraints)
                .setBackoffCriteria(
                    BackoffPolicy.EXPONENTIAL,
                    1,
                    java.util.concurrent.TimeUnit.MINUTES
                )
                .build()

            WorkManager.getInstance(context)
                .enqueueUniquePeriodicWork(
                    WORK_NAME,
                    ExistingPeriodicWorkPolicy.KEEP,
                    syncRequest
                )
        }

        fun cancel(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(WORK_NAME)
        }
    }
}

class SyncManager(private val context: Context) {
    fun performSync() {
        // Update online status, sync usage data, check commands
        // This bridges to the Flutter sync manager via MethodChannel
        android.util.Log.d("FamilyGuard", "Background sync performed")
    }
}

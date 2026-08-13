package com.familyguard.child_app

import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.EventChannel
import java.util.Calendar

class UsageStatsHandler(private val context: Context) {
    private val usageStatsManager: UsageStatsManager?
        get() = context.getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager

    fun hasUsageStatsPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.LOLLIPOP) return true
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as android.app.AppOpsManager
        val mode = appOps.checkOpNoThrow(
            android.app.AppOpsManager.OPSTR_GET_USAGE_STATS,
            android.os.Process.myUid(),
            context.packageName
        )
        return mode == android.app.AppOpsManager.MODE_ALLOWED
    }

    fun requestUsageStatsPermission() {
        val intent = Intent(android.provider.Settings.ACTION_USAGE_ACCESS_SETTINGS)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(intent)
    }

    fun getTodayUsageStats(): MutableMap<String, Any>? {
        if (!hasUsageStatsPermission()) return null
        val manager = usageStatsManager ?: return null

        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val startTime = calendar.timeInMillis
        val endTime = System.currentTimeMillis()

        val usageStats = manager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            startTime,
            endTime
        )

        val result = mutableMapOf<String, Any>()
        val appUsageList = mutableListOf<Map<String, Any>>()
        var totalMinutes = 0

        usageStats?.forEach { stats ->
            val totalTime = stats.totalTimeInForeground
            if (totalTime > 0) {
                val minutes = (totalTime / 60000).toInt()
                totalMinutes += minutes
                appUsageList.add(
                    mapOf(
                        "package_name" to stats.packageName,
                        "duration_minutes" to minutes
                    )
                )
            }
        }

        result["total_minutes"] = totalMinutes
        result["apps"] = appUsageList
        return result
    }

    fun getInstalledApps(): List<Map<String, Any>> {
        val pm = context.packageManager
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val activities = pm.queryIntentActivities(intent, 0)

        return activities.map { resolveInfo ->
            val appName = resolveInfo.loadLabel(pm).toString()
            val packageName = resolveInfo.activityInfo.packageName
            mapOf(
                "app_name" to appName,
                "package_name" to packageName,
                "is_system_app" to isSystemApp(packageName)
            )
        }.distinctBy { it["package_name"] }
    }

    private fun isSystemApp(packageName: String): Boolean {
        return try {
            val packageInfo = context.packageManager.getPackageInfo(packageName, 0)
            val appInfo = packageInfo.applicationInfo
            appInfo != null && (appInfo.flags and android.content.pm.ApplicationInfo.FLAG_SYSTEM) != 0
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }

    private var eventSink: EventChannel.EventSink? = null

    fun startListening(sink: EventChannel.EventSink) {
        eventSink = sink
    }

    fun stopListening() {
        eventSink = null
    }
}

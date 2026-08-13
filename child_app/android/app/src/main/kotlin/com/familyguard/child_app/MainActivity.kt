package com.familyguard.child_app

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.familyguard.child_app/platform"
    private val USAGE_CHANNEL = "com.familyguard.child_app/usage"

    private lateinit var usageStatsHandler: UsageStatsHandler
    private lateinit var devicePolicyHandler: DevicePolicyHandler
    private lateinit var restrictionEnforcer: RestrictionEnforcer

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        usageStatsHandler = UsageStatsHandler(this)
        devicePolicyHandler = DevicePolicyHandler(this)
        restrictionEnforcer = RestrictionEnforcer(this)

        // Method channel for platform-specific calls
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getPlatformVersion" -> {
                    result.success("Android ${Build.VERSION.RELEASE}")
                }
                "getUsageStats" -> {
                    val usage = usageStatsHandler.getTodayUsageStats()
                    result.success(usage)
                }
                "getInstalledApps" -> {
                    val apps = usageStatsHandler.getInstalledApps()
                    result.success(apps)
                }
                "blockApp" -> {
                    val packageName = call.argument<String>("package_name")
                    if (packageName != null) {
                        val success = restrictionEnforcer.blockApp(packageName)
                        result.success(success)
                    } else {
                        result.error("INVALID_ARGS", "package_name required", null)
                    }
                }
                "unblockApp" -> {
                    val packageName = call.argument<String>("package_name")
                    if (packageName != null) {
                        val success = restrictionEnforcer.unblockApp(packageName)
                        result.success(success)
                    } else {
                        result.error("INVALID_ARGS", "package_name required", null)
                    }
                }
                "isDeviceOwner" -> {
                    result.success(devicePolicyHandler.isDeviceOwner())
                }
                "requestDeviceOwner" -> {
                    devicePolicyHandler.requestDeviceOwner()
                    result.success(true)
                }
                "lockDevice" -> {
                    devicePolicyHandler.lockScreen()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // Event channel for streaming usage stats
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, USAGE_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    usageStatsHandler.startListening(events)
                }

                override fun onCancel(arguments: Any?) {
                    usageStatsHandler.stopListening()
                }
            }
        )
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        devicePolicyHandler.handleActivityResult(requestCode, resultCode)
    }
}

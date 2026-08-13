package com.familyguard.child_app

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

class RestrictionEnforcer(private val context: Context) {
    private val devicePolicyManager: DevicePolicyManager?
        get() = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager

    private val adminComponent: ComponentName
        get() = ComponentName(context, DevicePolicyHandler.FamilyGuardDeviceAdminReceiver::class.java)

    fun blockApp(packageName: String): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP &&
            devicePolicyManager?.isAdminActive(adminComponent) == true) {
            try {
                devicePolicyManager?.setApplicationHidden(adminComponent, packageName, true)
                true
            } catch (e: SecurityException) {
                false
            }
        } else {
            // Fallback: try to disable the app component
            try {
                val pm = context.packageManager
                pm.setApplicationEnabledSetting(
                    packageName,
                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED_USER,
                    0
                )
                true
            } catch (e: Exception) {
                false
            }
        }
    }

    fun unblockApp(packageName: String): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP &&
            devicePolicyManager?.isAdminActive(adminComponent) == true) {
            try {
                devicePolicyManager?.setApplicationHidden(adminComponent, packageName, false)
                true
            } catch (e: SecurityException) {
                false
            }
        } else {
            try {
                val pm = context.packageManager
                pm.setApplicationEnabledSetting(
                    packageName,
                    PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                    0
                )
                true
            } catch (e: Exception) {
                false
            }
        }
    }

    fun isAppBlocked(packageName: String): Boolean {
        return try {
            val pm = context.packageManager
            val state = pm.getApplicationEnabledSetting(packageName)
            state == PackageManager.COMPONENT_ENABLED_STATE_DISABLED_USER ||
                    state == PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        } catch (e: Exception) {
            false
        }
    }
}

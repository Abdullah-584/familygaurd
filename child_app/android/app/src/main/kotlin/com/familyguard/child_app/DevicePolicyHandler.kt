package com.familyguard.child_app

import android.app.admin.DeviceAdminReceiver
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.widget.Toast

class DevicePolicyHandler(private val context: Context) {
    private val devicePolicyManager: DevicePolicyManager?
        get() = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager

    private val adminComponent: ComponentName
        get() = ComponentName(context, FamilyGuardDeviceAdminReceiver::class.java)

    fun isDeviceOwner(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.LOLLIPOP) return false
        return devicePolicyManager?.isDeviceOwnerApp(context.packageName) ?: false
    }

    fun isAdminActive(): Boolean {
        return devicePolicyManager?.isAdminActive(adminComponent) ?: false
    }

    fun requestDeviceOwner() {
        // Device Owner must be set via ADB: adb shell dprovision --device-owner com.familyguard.child_app/.FamilyGuardDeviceAdminReceiver
        // This method shows instructions
        Toast.makeText(
            context,
            "To enable Device Owner, run: adb shell dpm set-device-owner com.familyguard.child_app/.FamilyGuardDeviceAdminReceiver",
            Toast.LENGTH_LONG
        ).show()

        // As fallback, request admin activation
        if (!isAdminActive()) {
            val intent = Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN)
            intent.putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, adminComponent)
            intent.putExtra(
                DevicePolicyManager.EXTRA_ADD_EXPLANATION,
                "FamilyGuard needs device admin to enforce app restrictions and screen time limits."
            )
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
        }
    }

    fun lockScreen() {
        devicePolicyManager?.lockNow()
    }

    fun handleActivityResult(requestCode: Int, resultCode: Int) {
        // Handle device admin activation result
    }

    class FamilyGuardDeviceAdminReceiver : DeviceAdminReceiver() {
        override fun onEnabled(context: Context, intent: Intent) {
            super.onEnabled(context, intent)
            Toast.makeText(context, "FamilyGuard device admin enabled", Toast.LENGTH_SHORT).show()
        }

        override fun onDisabled(context: Context, intent: Intent) {
            super.onDisabled(context, intent)
            Toast.makeText(context, "FamilyGuard device admin disabled", Toast.LENGTH_SHORT).show()
        }
    }
}

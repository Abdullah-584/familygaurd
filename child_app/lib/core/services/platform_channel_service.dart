import 'package:flutter/services.dart';

/// Dart-side bridge to the native Android enforcement layer.
///
/// Mirrors the MethodChannel handlers registered in `MainActivity.kt` on the
/// `com.familyguard.child_app/platform` channel.
class PlatformChannelService {
  static const MethodChannel _channel = MethodChannel('com.familyguard.child_app/platform');

  /// Today's usage stats from `UsageStatsManager`, or null when the
  /// usage-access permission is missing.
  Future<Map<String, dynamic>?> getTodayUsage() async {
    try {
      return await _channel.invokeMethod<Map<String, dynamic>>('getUsageStats');
    } catch (_) {
      return null;
    }
  }

  /// Launcher apps installed on the device.
  Future<List<Map<String, dynamic>>?> getInstalledApps() async {
    try {
      return await _channel.invokeMethod<List<Map<String, dynamic>>>('getInstalledApps');
    } catch (_) {
      return null;
    }
  }

  /// Blocks an app via Device Admin (or the PackageManager fallback).
  Future<bool> blockApp(String packageName) async {
    try {
      return await _channel.invokeMethod<bool>('blockApp', {'package_name': packageName}) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Unblocks an app previously restricted by [blockApp].
  Future<bool> unblockApp(String packageName) async {
    try {
      return await _channel.invokeMethod<bool>('unblockApp', {'package_name': packageName}) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isDeviceOwner() async {
    try {
      return await _channel.invokeMethod<bool>('isDeviceOwner') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> requestDeviceOwner() async {
    try {
      await _channel.invokeMethod('requestDeviceOwner');
    } catch (_) {
      // Device Owner must be provisioned over ADB on most devices.
    }
  }

  /// Locks the device immediately (requires an active Device Admin).
  Future<void> lockDevice() async {
    try {
      await _channel.invokeMethod('lockDevice');
    } catch (_) {
      // Ignore: some OEMs restrict lockNow outside Device Owner mode.
    }
  }
}

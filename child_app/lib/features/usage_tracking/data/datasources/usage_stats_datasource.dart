import 'package:flutter/services.dart';

class UsageStatsDataSource {
  static const MethodChannel _channel = MethodChannel('com.familyguard.child_app/platform');

  Future<Map<String, dynamic>?> getTodayUsage() async {
    try {
      return await _channel.invokeMethod<Map<String, dynamic>>('getUsageStats');
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> getInstalledApps() async {
    try {
      return await _channel.invokeMethod<List<Map<String, dynamic>>>('getInstalledApps');
    } catch (e) {
      return null;
    }
  }
}

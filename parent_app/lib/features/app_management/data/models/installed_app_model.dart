class InstalledApp {
  final String id;
  final String deviceId;
  final String packageName;
  final String appName;
  final String? appIconUrl;
  final String? category;
  final bool isSystemApp;
  final DateTime lastSyncedAt;

  InstalledApp({
    required this.id,
    required this.deviceId,
    required this.packageName,
    required this.appName,
    this.appIconUrl,
    this.category,
    this.isSystemApp = false,
    DateTime? lastSyncedAt,
  }) : lastSyncedAt = lastSyncedAt ?? DateTime.now();

  factory InstalledApp.fromJson(Map<String, dynamic> json) {
    return InstalledApp(
      id: json['id'] as String,
      deviceId: json['device_id'] as String,
      packageName: json['package_name'] as String,
      appName: json['app_name'] as String,
      appIconUrl: json['app_icon_url'] as String?,
      category: json['category'] as String?,
      isSystemApp: json['is_system_app'] as bool? ?? false,
      lastSyncedAt: json['last_synced_at'] != null
          ? DateTime.parse(json['last_synced_at'] as String)
          : DateTime.now(),
    );
  }
}

class AppWithUsage {
  final InstalledApp app;
  final int usageTodayMinutes;
  final int usageWeekMinutes;
  final String? restrictionType;
  final int? dailyLimitMinutes;

  AppWithUsage({
    required this.app,
    this.usageTodayMinutes = 0,
    this.usageWeekMinutes = 0,
    this.restrictionType,
    this.dailyLimitMinutes,
  });
}

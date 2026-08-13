class DashboardStats {
  final int totalScreenTimeMinutes;
  final String mostUsedApp;
  final int mostUsedAppMinutes;
  final int restrictedAppsCount;
  final int activeSchedulesCount;
  final int devicesCount;
  final int onlineDevicesCount;
  final int pendingRequestsCount;

  DashboardStats({
    this.totalScreenTimeMinutes = 0,
    this.mostUsedApp = 'N/A',
    this.mostUsedAppMinutes = 0,
    this.restrictedAppsCount = 0,
    this.activeSchedulesCount = 0,
    this.devicesCount = 0,
    this.onlineDevicesCount = 0,
    this.pendingRequestsCount = 0,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalScreenTimeMinutes: json['total_screen_time'] ?? 0,
      mostUsedApp: json['most_used_app'] ?? 'N/A',
      mostUsedAppMinutes: json['most_used_app_minutes'] ?? 0,
      restrictedAppsCount: json['restricted_apps_count'] ?? 0,
      activeSchedulesCount: json['active_schedules_count'] ?? 0,
      devicesCount: json['devices_count'] ?? 0,
      onlineDevicesCount: json['online_devices_count'] ?? 0,
      pendingRequestsCount: json['pending_requests_count'] ?? 0,
    );
  }
}

class DailyUsage {
  final DateTime date;
  final int minutes;

  DailyUsage({required this.date, required this.minutes});

  factory DailyUsage.fromJson(Map<String, dynamic> json) {
    return DailyUsage(
      date: DateTime.parse(json['usage_date'] as String),
      minutes: json['duration_minutes'] as int? ?? 0,
    );
  }
}

class AppUsageSummary {
  final String packageName;
  final String appName;
  final int durationMinutes;
  final double percentage;

  AppUsageSummary({
    required this.packageName,
    required this.appName,
    this.durationMinutes = 0,
    this.percentage = 0,
  });

  factory AppUsageSummary.fromJson(Map<String, dynamic> json, int totalMinutes) {
    final minutes = json['duration_minutes'] as int? ?? 0;
    return AppUsageSummary(
      packageName: json['package_name'] ?? '',
      appName: json['app_name'] ?? json['package_name'] ?? 'Unknown',
      durationMinutes: minutes,
      percentage: totalMinutes > 0 ? (minutes / totalMinutes) * 100 : 0,
    );
  }
}

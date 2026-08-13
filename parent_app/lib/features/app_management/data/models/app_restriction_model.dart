class AppRestriction {
  final String? id;
  final String deviceId;
  final String packageName;
  final String restrictionType;
  final int? dailyLimitMinutes;
  final int? weeklyLimitMinutes;
  final String? allowedStartTime;
  final String? allowedEndTime;
  final bool enabled;

  AppRestriction({
    this.id,
    required this.deviceId,
    required this.packageName,
    this.restrictionType = 'block',
    this.dailyLimitMinutes,
    this.weeklyLimitMinutes,
    this.allowedStartTime,
    this.allowedEndTime,
    this.enabled = true,
  });

  factory AppRestriction.fromJson(Map<String, dynamic> json) {
    return AppRestriction(
      id: json['id'] as String?,
      deviceId: json['device_id'] as String,
      packageName: json['package_name'] as String,
      restrictionType: json['restriction_type'] as String? ?? 'block',
      dailyLimitMinutes: json['daily_limit_minutes'] as int?,
      weeklyLimitMinutes: json['weekly_limit_minutes'] as int?,
      allowedStartTime: json['allowed_start_time'] as String?,
      allowedEndTime: json['allowed_end_time'] as String?,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'package_name': packageName,
      'restriction_type': restrictionType,
      'daily_limit_minutes': dailyLimitMinutes,
      'weekly_limit_minutes': weeklyLimitMinutes,
      'allowed_start_time': allowedStartTime,
      'allowed_end_time': allowedEndTime,
      'enabled': enabled,
    };
  }
}

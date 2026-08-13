class RestrictionModel {
  final String? id;
  final String deviceId;
  final String packageName;
  final String restrictionType;
  final int? dailyLimitMinutes;
  final int? weeklyLimitMinutes;
  final bool enabled;

  RestrictionModel({
    this.id,
    required this.deviceId,
    required this.packageName,
    this.restrictionType = 'block',
    this.dailyLimitMinutes,
    this.weeklyLimitMinutes,
    this.enabled = true,
  });

  factory RestrictionModel.fromJson(Map<String, dynamic> json) {
    return RestrictionModel(
      id: json['id'] as String?,
      deviceId: json['device_id'] as String,
      packageName: json['package_name'] as String,
      restrictionType: json['restriction_type'] as String? ?? 'block',
      dailyLimitMinutes: json['daily_limit_minutes'] as int?,
      weeklyLimitMinutes: json['weekly_limit_minutes'] as int?,
      enabled: json['enabled'] as bool? ?? true,
    );
  }
}

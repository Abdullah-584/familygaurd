class UsageRecord {
  final String id;
  final String deviceId;
  final String packageName;
  final DateTime usageDate;
  final int durationMinutes;
  final int launchCount;

  UsageRecord({
    required this.id,
    required this.deviceId,
    required this.packageName,
    required this.usageDate,
    this.durationMinutes = 0,
    this.launchCount = 0,
  });

  factory UsageRecord.fromJson(Map<String, dynamic> json) {
    return UsageRecord(
      id: json['id'] as String,
      deviceId: json['device_id'] as String,
      packageName: json['package_name'] as String,
      usageDate: DateTime.parse(json['usage_date'] as String),
      durationMinutes: json['duration_minutes'] as int? ?? 0,
      launchCount: json['launch_count'] as int? ?? 0,
    );
  }
}

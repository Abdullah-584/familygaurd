class UsageModel {
  final String packageName;
  final int durationMinutes;
  final int launchCount;
  final DateTime usageDate;

  UsageModel({
    required this.packageName,
    this.durationMinutes = 0,
    this.launchCount = 0,
    DateTime? usageDate,
  }) : usageDate = usageDate ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'package_name': packageName,
      'duration_minutes': durationMinutes,
      'launch_count': launchCount,
      'usage_date': usageDate.toIso8601String().split('T')[0],
    };
  }
}

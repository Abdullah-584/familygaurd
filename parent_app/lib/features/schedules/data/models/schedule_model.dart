class ScheduleModel {
  final String? id;
  final String deviceId;
  final String name;
  final String startTime;
  final String endTime;
  final List<int> daysOfWeek;
  final String restrictionAction;
  final bool enabled;
  final List<String> packageNames;
  final DateTime? createdAt;

  ScheduleModel({
    this.id,
    required this.deviceId,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.daysOfWeek,
    this.restrictionAction = 'block',
    this.enabled = true,
    this.packageNames = const [],
    this.createdAt,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as String?,
      deviceId: json['device_id'] as String,
      name: json['name'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      daysOfWeek: (json['days_of_week'] as List<dynamic>?)?.map((e) => e as int).toList() ?? [],
      restrictionAction: json['restriction_action'] as String? ?? 'block',
      enabled: json['enabled'] as bool? ?? true,
      packageNames: [],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'name': name,
      'start_time': startTime,
      'end_time': endTime,
      'days_of_week': daysOfWeek,
      'restriction_action': restrictionAction,
      'enabled': enabled,
    };
  }
}

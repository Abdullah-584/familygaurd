class ChildScheduleModel {
  final String id;
  final String name;
  final String startTime;
  final String endTime;
  final List<int> daysOfWeek;
  final String restrictionAction;
  final bool enabled;
  final List<String> packageNames;

  ChildScheduleModel({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.daysOfWeek,
    this.restrictionAction = 'block',
    this.enabled = true,
    this.packageNames = const [],
  });

  factory ChildScheduleModel.fromJson(Map<String, dynamic> json) {
    return ChildScheduleModel(
      id: json['id'] as String,
      name: json['name'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      daysOfWeek: (json['days_of_week'] as List?)?.map((e) => e as int).toList() ?? [],
      restrictionAction: json['restriction_action'] as String? ?? 'block',
      enabled: json['enabled'] as bool? ?? true,
      packageNames: [],
    );
  }
}

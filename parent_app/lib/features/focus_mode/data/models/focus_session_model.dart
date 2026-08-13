class FocusSession {
  final String? id;
  final String deviceId;
  final String parentId;
  final int durationMinutes;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final bool isActive;
  final List<String> allowedApps;

  FocusSession({
    this.id,
    required this.deviceId,
    required this.parentId,
    required this.durationMinutes,
    this.startedAt,
    this.endedAt,
    this.isActive = true,
    this.allowedApps = const [],
  });

  factory FocusSession.fromJson(Map<String, dynamic> json) {
    return FocusSession(
      id: json['id'] as String?,
      deviceId: json['device_id'] as String,
      parentId: json['parent_id'] as String,
      durationMinutes: json['duration_minutes'] as int? ?? 30,
      startedAt: json['started_at'] != null ? DateTime.parse(json['started_at'] as String) : null,
      endedAt: json['ended_at'] != null ? DateTime.parse(json['ended_at'] as String) : null,
      isActive: json['is_active'] as bool? ?? true,
      allowedApps: [],
    );
  }
}

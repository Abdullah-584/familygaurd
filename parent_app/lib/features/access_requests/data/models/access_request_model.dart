class AccessRequest {
  final String id;
  final String deviceId;
  final String packageName;
  final String? reason;
  final int requestedMinutes;
  final String status;
  final int? approvedMinutes;
  final DateTime requestedAt;
  final DateTime? resolvedAt;

  AccessRequest({
    required this.id,
    required this.deviceId,
    required this.packageName,
    this.reason,
    required this.requestedMinutes,
    this.status = 'pending',
    this.approvedMinutes,
    DateTime? requestedAt,
    this.resolvedAt,
  }) : requestedAt = requestedAt ?? DateTime.now();

  factory AccessRequest.fromJson(Map<String, dynamic> json) {
    return AccessRequest(
      id: json['id'] as String,
      deviceId: json['device_id'] as String,
      packageName: json['package_name'] as String,
      reason: json['reason'] as String?,
      requestedMinutes: json['requested_minutes'] as int? ?? 0,
      status: json['status'] as String? ?? 'pending',
      approvedMinutes: json['approved_minutes'] as int?,
      requestedAt: json['requested_at'] != null ? DateTime.parse(json['requested_at'] as String) : DateTime.now(),
      resolvedAt: json['resolved_at'] != null ? DateTime.parse(json['resolved_at'] as String) : null,
    );
  }
}

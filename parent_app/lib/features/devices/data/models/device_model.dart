class DeviceModel {
  final String id;
  final String parentId;
  final String deviceName;
  final String deviceIdentifier;
  final String? androidVersion;
  final String? appVersion;
  final String enrollmentStatus;
  final bool isOnline;
  final DateTime? lastSeenAt;
  final DateTime createdAt;

  DeviceModel({
    required this.id,
    required this.parentId,
    required this.deviceName,
    required this.deviceIdentifier,
    this.androidVersion,
    this.appVersion,
    this.enrollmentStatus = 'pending',
    this.isOnline = false,
    this.lastSeenAt,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      id: json['id'] as String,
      parentId: json['parent_id'] as String,
      deviceName: json['device_name'] as String,
      deviceIdentifier: json['device_identifier'] as String? ?? '',
      androidVersion: json['android_version'] as String?,
      appVersion: json['app_version'] as String?,
      enrollmentStatus: json['enrollment_status'] as String? ?? 'pending',
      isOnline: json['is_online'] as bool? ?? false,
      lastSeenAt: json['last_seen_at'] != null
          ? DateTime.parse(json['last_seen_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_name': deviceName,
      'parent_id': parentId,
    };
  }

  String get statusLabel {
    switch (enrollmentStatus) {
      case 'active': return isOnline ? 'Online' : 'Offline';
      case 'pending': return 'Pending';
      case 'paired': return 'Paired';
      case 'deactivated': return 'Deactivated';
      default: return enrollmentStatus;
    }
  }
}

class EnrollmentModel {
  final String deviceId;
  final String parentId;
  final String deviceName;
  final bool isEnrolled;
  final DateTime? enrolledAt;

  EnrollmentModel({
    required this.deviceId,
    required this.parentId,
    required this.deviceName,
    this.isEnrolled = false,
    this.enrolledAt,
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    return EnrollmentModel(
      deviceId: json['id'] as String,
      parentId: json['parent_id'] as String,
      deviceName: json['device_name'] as String? ?? '',
      isEnrolled: json['enrollment_status'] == 'active',
      enrolledAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }
}

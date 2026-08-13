class CommandModel {
  final String id;
  final String deviceId;
  final String parentId;
  final String commandType;
  final Map<String, dynamic> payload;
  final String status;
  final DateTime createdAt;
  final DateTime? executedAt;

  CommandModel({
    required this.id,
    required this.deviceId,
    required this.parentId,
    required this.commandType,
    this.payload = const {},
    this.status = 'PENDING',
    DateTime? createdAt,
    this.executedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory CommandModel.fromJson(Map<String, dynamic> json) {
    return CommandModel(
      id: json['id'] as String,
      deviceId: json['device_id'] as String,
      parentId: json['parent_id'] as String,
      commandType: json['command_type'] as String,
      payload: json['payload'] as Map<String, dynamic>? ?? {},
      status: json['status'] as String? ?? 'PENDING',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
      executedAt: json['executed_at'] != null ? DateTime.parse(json['executed_at'] as String) : null,
    );
  }
}

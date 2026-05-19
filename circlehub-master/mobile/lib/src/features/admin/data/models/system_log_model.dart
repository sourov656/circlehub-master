import '../../domain/entities/system_log_entity.dart';

class SystemLogModel extends SystemLogEntity {
  const SystemLogModel({
    required super.id,
    required super.adminName,
    required super.action,
    required super.target,
    required super.timestamp,
  });

  factory SystemLogModel.fromJson(Map<String, dynamic> json) {
    return SystemLogModel(
      id: json['id']?.toString() ?? '',
      adminName: json['admin_name']?.toString() ?? 'System',
      action: json['action']?.toString() ?? '',
      target: json['target']?.toString() ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

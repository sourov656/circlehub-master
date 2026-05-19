import 'package:equatable/equatable.dart';

class SystemLogEntity extends Equatable {
  const SystemLogEntity({
    required this.id,
    required this.adminName,
    required this.action,
    required this.target,
    required this.timestamp,
  });

  final String id;
  final String adminName;
  final String action;
  final String target;
  final DateTime timestamp;

  @override
  List<Object?> get props => [id, adminName, action, target, timestamp];
}

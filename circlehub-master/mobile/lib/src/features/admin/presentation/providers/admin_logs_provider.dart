import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/system_log_entity.dart';
import 'admin_repository_provider.dart';

final adminLogsProvider = FutureProvider<List<SystemLogEntity>>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository.getSystemLogs();
});

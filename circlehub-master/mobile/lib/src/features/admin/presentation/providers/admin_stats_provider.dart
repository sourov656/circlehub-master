import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/admin_stats_entity.dart';
import 'admin_repository_provider.dart';

final adminStatsProvider = FutureProvider<AdminStatsEntity>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository.getStats();
});

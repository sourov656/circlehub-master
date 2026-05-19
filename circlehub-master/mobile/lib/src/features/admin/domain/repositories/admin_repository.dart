import '../../../auth/domain/entities/user_entity.dart';
import '../../../items/domain/entities/item_entity.dart';
import '../entities/admin_stats_entity.dart';
import '../entities/system_log_entity.dart';

abstract class AdminRepository {
  Future<AdminStatsEntity> getStats();

  Future<List<UserEntity>> getUsers({
    String? query,
    String? role,
    bool? isBanned,
  });

  Future<void> updateUserRole(String userId, String role);

  Future<void> updateUserStatus({
    required String userId,
    bool? isBanned,
    String? banReason,
    bool? isVerified,
    bool? isActive,
  });

  Future<List<ItemEntity>> getItemsModeration();

  Future<void> moderateItem(String itemId, String action); // 'hide', 'delete', 'approve'

  Future<List<SystemLogEntity>> getSystemLogs();
}

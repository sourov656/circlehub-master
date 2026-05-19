import 'package:dio/dio.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../items/data/models/item_model.dart';
import '../../../items/domain/entities/item_entity.dart';
import '../../domain/entities/admin_stats_entity.dart';
import '../../domain/entities/system_log_entity.dart';
import '../../domain/repositories/admin_repository.dart';
import '../models/admin_stats_model.dart';
import '../models/system_log_model.dart';

class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<AdminStatsEntity> getStats() async {
    final response = await _dio.get('/api/admin/stats');
    return AdminStatsModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<UserEntity>> getUsers({
    String? query,
    String? role,
    bool? isBanned,
  }) async {
    final response = await _dio.get(
      '/api/admin/users',
      queryParameters: {
        if (query != null) 'query': query,
        if (role != null) 'role': role,
        if (isBanned != null) 'is_banned': isBanned,
      },
    );

    final list = response.data as List<dynamic>;
    return list.map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> updateUserRole(String userId, String role) async {
    await _dio.patch('/api/admin/users/$userId/role', data: {'role': role});
  }

  @override
  Future<void> updateUserStatus({
    required String userId,
    bool? isBanned,
    String? banReason,
    bool? isVerified,
    bool? isActive,
  }) async {
    await _dio.patch(
      '/api/admin/users/$userId/status',
      data: {
        if (isBanned != null) 'is_banned': isBanned,
        if (banReason != null) 'ban_reason': banReason,
        if (isVerified != null) 'is_verified': isVerified,
        if (isActive != null) 'is_active': isActive,
      },
    );
  }

  @override
  Future<List<ItemEntity>> getItemsModeration() async {
    final response = await _dio.get('/api/admin/items/moderation');
    final list = response.data as List<dynamic>;
    return list.map((e) => ItemModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> moderateItem(String itemId, String action) async {
    await _dio.post('/api/admin/items/$itemId/moderate', data: {'action': action});
  }

  @override
  Future<List<SystemLogEntity>> getSystemLogs() async {
    final response = await _dio.get('/api/admin/logs');
    final list = response.data as List<dynamic>;
    return list.map((e) => SystemLogModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}

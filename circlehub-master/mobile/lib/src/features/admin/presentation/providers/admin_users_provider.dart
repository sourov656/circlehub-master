import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/domain/entities/user_entity.dart';
import 'admin_repository_provider.dart';

class AdminUsersNotifier extends StateNotifier<AsyncValue<List<UserEntity>>> {
  AdminUsersNotifier(this._ref) : super(const AsyncValue.loading()) {
    getUsers();
  }

  final Ref _ref;
  String? _query;
  String? _role;

  Future<void> getUsers({String? query, String? role}) async {
    state = const AsyncValue.loading();
    _query = query ?? _query;
    _role = role ?? _role;

    try {
      final repository = _ref.read(adminRepositoryProvider);
      final users = await repository.getUsers(query: _query, role: _role);
      state = AsyncValue.data(users);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateUserRole(String userId, String role) async {
    try {
      final repository = _ref.read(adminRepositoryProvider);
      await repository.updateUserRole(userId, role);
      await getUsers(); // Refresh list
    } catch (e) {
      // Handle error
    }
  }

  Future<void> toggleUserBan(String userId, bool isBanned) async {
    try {
      final repository = _ref.read(adminRepositoryProvider);
      await repository.updateUserStatus(userId: userId, isBanned: isBanned);
      await getUsers(); // Refresh list
    } catch (e) {
      // Handle error
    }
  }
}

final adminUsersProvider =
    StateNotifierProvider<AdminUsersNotifier, AsyncValue<List<UserEntity>>>((ref) {
  return AdminUsersNotifier(ref);
});

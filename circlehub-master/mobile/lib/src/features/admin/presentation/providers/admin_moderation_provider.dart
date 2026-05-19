import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../items/domain/entities/item_entity.dart';
import 'admin_repository_provider.dart';

class AdminModerationNotifier extends StateNotifier<AsyncValue<List<ItemEntity>>> {
  AdminModerationNotifier(this._ref) : super(const AsyncValue.loading()) {
    getItems();
  }

  final Ref _ref;

  Future<void> getItems() async {
    state = const AsyncValue.loading();
    try {
      final repository = _ref.read(adminRepositoryProvider);
      final items = await repository.getItemsModeration();
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> moderateItem(String itemId, String action) async {
    try {
      final repository = _ref.read(adminRepositoryProvider);
      await repository.moderateItem(itemId, action);
      await getItems(); // Refresh list
    } catch (e) {
      // Handle error
    }
  }
}

final adminModerationProvider =
    StateNotifierProvider<AdminModerationNotifier, AsyncValue<List<ItemEntity>>>((ref) {
  return AdminModerationNotifier(ref);
});

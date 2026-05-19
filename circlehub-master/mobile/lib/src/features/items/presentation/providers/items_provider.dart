import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/repositories/items_repository_impl.dart';
import '../../domain/entities/home_data.dart';
import '../../domain/entities/item_entity.dart';
import '../../domain/repositories/items_repository.dart';

// ─── Repository ───────────────────────────────────────────────────────────────

final itemsRepositoryProvider = Provider<ItemsRepository>((ref) {
  return ItemsRepositoryImpl(ref.watch(dioProvider));
});

// ─── Home Data ────────────────────────────────────────────────────────────────

final homeDataProvider = FutureProvider<HomeData>((ref) async {
  final result =
      await ref.watch(itemsRepositoryProvider).getHomeData(limit: 5);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});

// ─── My Items ────────────────────────────────────────────────────────────────

final myItemsProvider = FutureProvider.autoDispose<List<ItemEntity>>((ref) async {
  final result = await ref.watch(itemsRepositoryProvider).getMyItems();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (items) => items,
  );
});

// ─── Items List State ─────────────────────────────────────────────────────────

class ItemsFilter {
  const ItemsFilter({
    required this.type,
    this.search = '',
    this.category = '',
    this.date = '',
    this.location = '',
  });

  final String type;
  final String search;
  final String category;
  final String date;
  final String location;

  ItemsFilter copyWith({
    String? type,
    String? search,
    String? category,
    String? date,
    String? location,
  }) =>
      ItemsFilter(
        type: type ?? this.type,
        search: search ?? this.search,
        category: category ?? this.category,
        date: date ?? this.date,
        location: location ?? this.location,
      );

  // Needed for family key equality
  @override
  bool operator ==(Object other) =>
      other is ItemsFilter &&
      other.type == type &&
      other.search == search &&
      other.category == category &&
      other.date == date &&
      other.location == location;

  @override
  int get hashCode => Object.hash(type, search, category, date, location);
}

class ItemsState {
  const ItemsState({
    this.items = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.currentPage = 1,
    this.totalPages = 1,
  });

  final List<ItemEntity> items;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final int currentPage;
  final int totalPages;

  bool get hasMore => currentPage < totalPages;

  ItemsState copyWith({
    List<ItemEntity>? items,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    int? currentPage,
    int? totalPages,
  }) =>
      ItemsState(
        items: items ?? this.items,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        error: error,
        currentPage: currentPage ?? this.currentPage,
        totalPages: totalPages ?? this.totalPages,
      );
}

// Uses AutoDisposeFamilyNotifier so each filter combo gets its own instance.
class ItemsNotifier
    extends AutoDisposeFamilyNotifier<ItemsState, ItemsFilter> {
  ItemsFilter _currentFilter = const ItemsFilter(type: 'lost');

  @override
  ItemsState build(ItemsFilter arg) {
    _currentFilter = arg;
    
    // We don't call _fetchFirstPage() directly here anymore, 
    // instead we do it after returning the initial state 
    // to avoid potential issues during initialization.
    Future.microtask(() => _fetchFirstPage());
    
    return const ItemsState(isLoading: true);
  }

  Future<void> _fetchFirstPage() async {
    final result = await ref.read(itemsRepositoryProvider).getItems(
          type: _currentFilter.type,
          page: 1,
          search: _currentFilter.search,
          category: _currentFilter.category,
          date: _currentFilter.date,
          location: _currentFilter.location,
        );
    result.fold(
      (failure) => state = ItemsState(error: failure.message),
      (data) => state = ItemsState(
        items: List<ItemEntity>.from(data.items),
        currentPage: data.page,
        totalPages: data.pages,
      ),
    );
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore) return;
    state = state.copyWith(isLoadingMore: true);
    final nextPage = state.currentPage + 1;
    final result = await ref.read(itemsRepositoryProvider).getItems(
          type: _currentFilter.type,
          page: nextPage,
          search: _currentFilter.search,
          category: _currentFilter.category,
          date: _currentFilter.date,
          location: _currentFilter.location,
        );
    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (data) => state = state.copyWith(
        items: [...state.items, ...List<ItemEntity>.from(data.items)],
        currentPage: data.page,
        totalPages: data.pages,
        isLoadingMore: false,
      ),
    );
  }

  Future<void> refresh() async {
    state = const ItemsState(isLoading: true);
    await _fetchFirstPage();
  }

  void updateFilter(ItemsFilter filter) {
    _currentFilter = filter;
    state = const ItemsState(isLoading: true);
    _fetchFirstPage();
  }
}

// Family provider — one instance per unique ItemsFilter.
final itemsProvider = NotifierProvider.autoDispose
    .family<ItemsNotifier, ItemsState, ItemsFilter>(
  () => ItemsNotifier(),
);

// ─── Single Item ──────────────────────────────────────────────────────────────

final itemDetailProvider =
    FutureProvider.autoDispose.family<ItemEntity, ({String id, String type})>((ref, arg) async {
  final result = await ref.read(itemsRepositoryProvider).getItem(arg.id, arg.type);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (item) => item,
  );
});

// ─── Reporting ───────────────────────────────────────────────────────────────

final reportItemProvider = StateNotifierProvider.autoDispose<
    ReportItemNotifier, AsyncValue<ItemEntity?>>((ref) {
  return ReportItemNotifier(ref.watch(itemsRepositoryProvider));
});

class ReportItemNotifier extends StateNotifier<AsyncValue<ItemEntity?>> {
  ReportItemNotifier(this._repository) : super(const AsyncValue.data(null));

  final ItemsRepository _repository;

  Future<void> submit(Map<String, dynamic> data) async {
    state = const AsyncValue.loading();
    final result = await _repository.createItem(data);
    state = result.fold(
      (failure) => AsyncValue.error(failure.message, StackTrace.current),
      (item) => AsyncValue.data(item),
    );
  }
}

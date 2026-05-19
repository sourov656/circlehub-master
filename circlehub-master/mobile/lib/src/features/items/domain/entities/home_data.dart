import 'package:equatable/equatable.dart';

/// Dashboard stats shown on the home screen.
class HomeStats extends Equatable {
  const HomeStats({
    required this.itemsRecovered,
    required this.activeUsers,
    required this.itemsShared,
    required this.successRate,
  });

  final int itemsRecovered;
  final int activeUsers;
  final int itemsShared;
  final double successRate;

  @override
  List<Object?> get props =>
      [itemsRecovered, activeUsers, itemsShared, successRate];
}

/// A lightweight summary of a recent-activity item from `/api/home`.
class ActivityItem extends Equatable {
  const ActivityItem({
    required this.id,
    required this.type,
    required this.title,
    required this.location,
    required this.time,
  });

  final String id;
  final String type; // 'lost' | 'found' | 'share'
  final String title;
  final String location;
  final String time; // human-readable e.g. "3 hours ago"

  @override
  List<Object?> get props => [id, type, title, location, time];
}

/// Combined home-page payload.
class HomeData extends Equatable {
  const HomeData({required this.stats, required this.recentActivity});

  final HomeStats stats;
  final List<ActivityItem> recentActivity;

  List<ActivityItem> get lostItems =>
      recentActivity.where((i) => i.type == 'lost').toList();
  List<ActivityItem> get foundItems =>
      recentActivity.where((i) => i.type == 'found').toList();
  List<ActivityItem> get sharedItems =>
      recentActivity.where((i) => i.type == 'share').toList();

  @override
  List<Object?> get props => [stats, recentActivity];
}

/// Paginated items result.
class PaginatedItems extends Equatable {
  const PaginatedItems({
    required this.items,
    required this.total,
    required this.page,
    required this.pages,
  });

  final List<dynamic> items; // List<ItemEntity> at runtime
  final int total;
  final int page;
  final int pages;

  bool get hasNextPage => page < pages;

  @override
  List<Object?> get props => [items, total, page, pages];
}

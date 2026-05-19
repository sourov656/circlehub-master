import '../../domain/entities/home_data.dart';

class HomeStatsModel extends HomeStats {
  const HomeStatsModel({
    required super.itemsRecovered,
    required super.activeUsers,
    required super.itemsShared,
    required super.successRate,
  });

  factory HomeStatsModel.fromJson(Map<String, dynamic> json) => HomeStatsModel(
        itemsRecovered:
            (json['items_recovered'] as num?)?.toInt() ?? 0,
        activeUsers: (json['active_users'] as num?)?.toInt() ?? 0,
        itemsShared: (json['items_shared'] as num?)?.toInt() ?? 0,
        successRate:
            (json['success_rate'] as num?)?.toDouble() ?? 0.0,
      );
}

class ActivityItemModel extends ActivityItem {
  const ActivityItemModel({
    required super.id,
    required super.type,
    required super.title,
    required super.location,
    required super.time,
  });

  factory ActivityItemModel.fromJson(Map<String, dynamic> json) =>
      ActivityItemModel(
        id: json['id']?.toString() ?? '',
        type: json['type']?.toString() ?? 'lost',
        title: json['title']?.toString() ?? '',
        location: json['location']?.toString() ?? '',
        time: json['time']?.toString() ?? '',
      );
}

class HomeDataModel extends HomeData {
  const HomeDataModel({
    required super.stats,
    required super.recentActivity,
  });

  factory HomeDataModel.fromJson(Map<String, dynamic> json) {
    final stats = HomeStatsModel.fromJson(
      json['stats'] as Map<String, dynamic>? ?? {},
    );
    final activity = (json['recent_activity'] as List<dynamic>? ?? [])
        .map((e) =>
            ActivityItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return HomeDataModel(stats: stats, recentActivity: activity);
  }
}

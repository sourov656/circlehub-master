import '../../domain/entities/admin_stats_entity.dart';

class AdminStatsModel extends AdminStatsEntity {
  const AdminStatsModel({
    required super.totalUsers,
    required super.activeItems,
    required super.resolvedClaims,
    required super.pendingReports,
    required super.weeklyActivity,
  });

  factory AdminStatsModel.fromJson(Map<String, dynamic> json) {
    return AdminStatsModel(
      totalUsers: json['total_users'] as int? ?? 0,
      activeItems: json['active_items'] as int? ?? 0,
      resolvedClaims: json['resolved_claims'] as int? ?? 0,
      pendingReports: json['pending_reports'] as int? ?? 0,
      weeklyActivity: (json['weekly_activity'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
    );
  }
}

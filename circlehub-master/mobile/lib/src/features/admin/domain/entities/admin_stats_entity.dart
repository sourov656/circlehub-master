import 'package:equatable/equatable.dart';

class AdminStatsEntity extends Equatable {
  const AdminStatsEntity({
    required this.totalUsers,
    required this.activeItems,
    required this.resolvedClaims,
    required this.pendingReports,
    required this.weeklyActivity,
  });

  final int totalUsers;
  final int activeItems;
  final int resolvedClaims;
  final int pendingReports;
  final List<double> weeklyActivity;

  @override
  List<Object?> get props => [
        totalUsers,
        activeItems,
        resolvedClaims,
        pendingReports,
        weeklyActivity,
      ];
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/items/presentation/pages/item_detail_page.dart';
import '../../features/items/presentation/pages/items_list_page.dart';
import '../../features/items/presentation/pages/report_item_page.dart';
import '../../features/claims/presentation/pages/claim_form_page.dart';
import '../../features/claims/presentation/pages/my_claims_page.dart';
import '../../features/claims/presentation/pages/incoming_claims_page.dart';
import '../../features/home/presentation/pages/notifications_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/user_management_page.dart';
import '../../features/admin/presentation/pages/content_moderation_page.dart';
import '../../features/admin/presentation/pages/system_logs_page.dart';
import '../../features/items/domain/entities/item_entity.dart';
import '../../shared/widgets/main_shell.dart';
import 'router_notifier.dart';

/// Named route paths used across the app.
abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const itemsList = '/items';
  static const itemDetail = '/items/detail';
  static const reportItem = '/report';
  static const profile = '/profile';
  static const claimForm = '/claim';
  static const myClaims = '/my-claims';
  static const incomingClaims = '/incoming-claims';
  static const notifications = '/notifications';
  static const adminDashboard = '/admin';
  static const adminUsers = '/admin/users';
  static const adminModeration = '/admin/moderation';
  static const adminLogs = '/admin/logs';
}

/// The GoRouter is created ONCE and never recreated.
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      // Routes WITHOUT bottom nav
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (_, __) => const NoTransitionPage(child: SplashPage()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (_, __) => const MaterialPage(child: LoginPage()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (_, __) => const MaterialPage(child: RegisterPage()),
      ),

      // Routes WITH bottom nav
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (_, __) => const FadeTransitionPage(child: HomePage()),
          ),
          GoRoute(
            path: AppRoutes.itemsList,
            pageBuilder: (context, state) {
              final type = state.extra as String? ?? 'lost';
              return FadeTransitionPage(
                child: ItemsListPage(initialType: type),
              );
            },
          ),
          GoRoute(
            path: '${AppRoutes.itemDetail}/:type/:id',
            pageBuilder: (context, state) {
              final id = state.pathParameters['id']!;
              final type = state.pathParameters['type']!;
              return FadeTransitionPage(
                child: ItemDetailPage(itemId: id, itemType: type),
              );
            },
          ),
          GoRoute(
            path: AppRoutes.reportItem,
            pageBuilder: (_, __) => const FadeTransitionPage(child: ReportItemPage()),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (_, __) => const FadeTransitionPage(child: ProfilePage()),
          ),
          GoRoute(
            path: AppRoutes.claimForm,
            pageBuilder: (context, state) {
              final item = state.extra as ItemEntity;
              return FadeTransitionPage(child: ClaimFormPage(item: item));
            },
          ),
          GoRoute(
            path: AppRoutes.myClaims,
            pageBuilder: (_, __) => const FadeTransitionPage(child: MyClaimsPage()),
          ),
          GoRoute(
            path: AppRoutes.incomingClaims,
            pageBuilder: (_, __) => const FadeTransitionPage(child: IncomingClaimsPage()),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            pageBuilder: (_, __) => const FadeTransitionPage(child: NotificationsPage()),
          ),
          GoRoute(
            path: AppRoutes.adminDashboard,
            pageBuilder: (_, __) => const FadeTransitionPage(child: AdminDashboardPage()),
          ),
          GoRoute(
            path: AppRoutes.adminUsers,
            pageBuilder: (_, __) => const FadeTransitionPage(child: UserManagementPage()),
          ),
          GoRoute(
            path: AppRoutes.adminModeration,
            pageBuilder: (_, __) => const FadeTransitionPage(child: ContentModerationPage()),
          ),
          GoRoute(
            path: AppRoutes.adminLogs,
            pageBuilder: (_, __) => const FadeTransitionPage(child: SystemLogsPage()),
          ),
        ],
      ),
    ],
  );
});

/// A simple fade transition page to make tab switching feel smoother.
class FadeTransitionPage extends CustomTransitionPage<void> {
  const FadeTransitionPage({
    required super.child,
    super.key,
  }) : super(
          transitionsBuilder: _transitionsBuilder,
          transitionDuration: const Duration(milliseconds: 200),
        );

  static Widget _transitionsBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      FadeTransition(opacity: animation, child: child);
}

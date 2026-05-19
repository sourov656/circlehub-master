import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';

/// A [ChangeNotifier] that bridges Riverpod's [authProvider] to GoRouter's
/// [refreshListenable].
///
/// Every time [authProvider] emits a new value, [notifyListeners] is called,
/// which tells GoRouter to re-run its `redirect` logic — without recreating
/// the GoRouter instance.
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    // Listen to auth state changes and ping GoRouter to re-evaluate redirect.
    _ref.listen<AsyncValue<AuthState>>(
      authProvider,
      (_, __) => notifyListeners(),
    );
  }

  final Ref _ref;

  /// Called by GoRouter's `redirect` function to decide where to send the user.
  String? redirect(BuildContext context, GoRouterState state) {
    final authAsync = _ref.read(authProvider);

    // While auth is still loading (async or our custom Loading state), stay put.
    if (authAsync.isLoading) return null;
    final value = authAsync.valueOrNull;
    if (value is AuthStateLoading) return null;

    final location = state.matchedLocation;
    final onSplash = location == '/';
    final onAuth = location == '/login' || location == '/register';
    
    // Define public routes that don't require authentication
    final isPublicRoute = onAuth || 
                         location == '/home' || 
                         location.startsWith('/items');

    if (value is AuthStateAuthenticated) {
      final isAdminPage = location.startsWith('/admin');
      if (isAdminPage && !value.user.isAdmin) {
        return '/home'; // Kick non-admins back to home
      }

      // Authenticated → bounce off splash/auth pages to home.
      if (onSplash || onAuth) return '/home';
    } else {
      // Not authenticated → if trying to access a protected route, redirect to login.
      if (!isPublicRoute && !onSplash) {
        return '/login';
      }
      
      // On splash while unauthenticated → redirect to home.
      if (onSplash) return '/home';
    }
    return null;
  }
}

// Keep this as a plain Provider so GoRouter is created once and reused.
final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

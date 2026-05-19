import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

// ─── Repository Provider ─────────────────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    dio: ref.watch(dioProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

// ─── Auth State ──────────────────────────────────────────────────────────────

/// Represents the current authentication session state.
sealed class AuthState {
  const AuthState();
}

/// Checking secure storage on app launch.
class AuthStateLoading extends AuthState {
  const AuthStateLoading();
}

/// User is authenticated.
class AuthStateAuthenticated extends AuthState {
  const AuthStateAuthenticated(this.user);
  final UserEntity user;
}

/// User is not authenticated (or logged out).
class AuthStateUnauthenticated extends AuthState {
  const AuthStateUnauthenticated();
}

/// An auth operation failed.
class AuthStateError extends AuthState {
  const AuthStateError(this.message);
  final String message;
}

// ─── Auth Notifier ───────────────────────────────────────────────────────────

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    // On startup: check if a token exists and try to restore the session.
    final repo = ref.read(authRepositoryProvider);
    final isAuth = await repo.isAuthenticated();
    if (!isAuth) return const AuthStateUnauthenticated();

    final cached = await repo.getCachedUser();
    if (cached != null) return AuthStateAuthenticated(cached);

    // Token exists but no cached user → fetch from API.
    final result = await repo.getProfile();
    return result.fold(
      (failure) => const AuthStateUnauthenticated(),
      (user) => AuthStateAuthenticated(user),
    );
  }

  // ─── Login ────────────────────────────────────────────────────────────────

  Future<void> login({required String email, required String password}) async {
    state = const AsyncValue.data(AuthStateLoading());
    final result = await ref.read(authRepositoryProvider).login(
          email: email,
          password: password,
        );
    result.fold(
      (failure) =>
          state = AsyncValue.data(AuthStateError(failure.message)),
      (user) =>
          state = AsyncValue.data(AuthStateAuthenticated(user)),
    );
  }

  // ─── Register ────────────────────────────────────────────────────────────

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? studentId,
    String? phone,
  }) async {
    state = const AsyncValue.data(AuthStateLoading());
    final result = await ref.read(authRepositoryProvider).register(
          name: name,
          email: email,
          password: password,
          studentId: studentId,
          phone: phone,
        );
    result.fold(
      (failure) =>
          state = AsyncValue.data(AuthStateError(failure.message)),
      (user) =>
          state = AsyncValue.data(AuthStateAuthenticated(user)),
    );
  }

  // ─── Logout ───────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncValue.data(AuthStateUnauthenticated());
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

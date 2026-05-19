import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/user_entity.dart';

/// Abstract contract for authentication operations.
///
/// The data layer provides the concrete implementation.
abstract interface class AuthRepository {
  /// Authenticates a user with [email] and [password].
  /// On success, stores the token and returns the [UserEntity].
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  /// Registers a new user account.
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String password,
    String? studentId,
    String? phone,
  });

  /// Fetches the profile of the currently authenticated user.
  Future<Either<Failure, UserEntity>> getProfile();

  /// Clears the stored token and signs the user out.
  Future<void> logout();

  /// Returns the locally-cached [UserEntity], or null if not logged in.
  Future<UserEntity?> getCachedUser();

  /// Returns `true` if a valid token exists in secure storage.
  Future<bool> isAuthenticated();
}

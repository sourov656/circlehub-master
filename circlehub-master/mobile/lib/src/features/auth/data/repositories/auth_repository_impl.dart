import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

/// Concrete implementation of [AuthRepository].
///
/// Talks to the CircleHub REST API and persists the JWT + user profile
/// in [FlutterSecureStorage].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required Dio dio, required FlutterSecureStorage storage})
      : _dio = dio,
        _storage = storage;

  final Dio _dio;
  final FlutterSecureStorage _storage;

  // ─── Login ──────────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: {'email': email, 'password': password},
      );
      final body = response.data!;
      final isSuccess = response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300;

      if (isSuccess) {
        try {
          final userMap = body['user'] as Map<String, dynamic>?;
          final tokensMap = body['tokens'] as Map<String, dynamic>?;

          if (userMap == null || tokensMap == null || tokensMap['accessToken'] == null) {
            return Left(Failure('Invalid response: user or accessToken missing.'));
          }

          final user = UserModel.fromJson(userMap);
          final token = tokensMap['accessToken'] as String;

          await _persistSession(token, user);
          return Right(user);
        } catch (e) {
          return Left(Failure('Data parsing error: $e'));
        }
      } else {
        return Left(Failure(
          body['message'] as String? ?? body['error'] as String? ?? 'Login failed.',
          statusCode: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── Register ────────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String password,
    String? studentId,
    String? phone,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          if (studentId != null) 'student_id': studentId,
          if (phone != null) 'phone': phone,
        },
      );

      final body = response.data!;
      final isSuccess = response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300;

      if (isSuccess) {
        try {
          final userMap = body['user'] as Map<String, dynamic>?;
          final tokensMap = body['tokens'] as Map<String, dynamic>?;

          if (userMap == null || tokensMap == null || tokensMap['accessToken'] == null) {
            return Left(Failure('Invalid response: user or accessToken missing.'));
          }

          final user = UserModel.fromJson(userMap);
          final token = tokensMap['accessToken'] as String;

          await _persistSession(token, user);
          return Right(user);
        } catch (e) {
          return Left(Failure('Data parsing error: $e'));
        }
      } else {
        return Left(Failure(
          body['message'] as String? ?? body['error'] as String? ?? 'Registration failed.',
          statusCode: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── Get Profile ─────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, UserEntity>> getProfile() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/user/profile');
      final body = response.data!;
      final isSuccess = response.statusCode == 200;

      if (isSuccess) {
        final userMap = (body['user'] ?? body['data'] ?? body) as Map<String, dynamic>;
        final user = UserModel.fromJson(userMap);
        
        // Refresh cache
        await _storage.write(
          key: AppConstants.userKey,
          value: jsonEncode(user.toJson()),
        );
        return Right(user);
      } else {
        return Left(Failure(
          body['message'] as String? ?? body['error'] as String? ?? 'Could not fetch profile.',
          statusCode: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── Logout ──────────────────────────────────────────────────────────────

  @override
  Future<void> logout() async {
    try {
      await Future.wait([
        _storage.delete(key: AppConstants.accessTokenKey),
        _storage.delete(key: AppConstants.userKey),
      ]);
    } catch (e) {
      // Log storage error but don't let it crash the logout flow
      print('Error during storage logout: $e');
    }
  }

  // ─── Cached User ─────────────────────────────────────────────────────────

  @override
  Future<UserEntity?> getCachedUser() async {
    try {
      final raw = await _storage.read(key: AppConstants.userKey);
      if (raw == null) return null;
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      print('Error reading cached user: $e');
      return null;
    }
  }

  // ─── Auth Check ──────────────────────────────────────────────────────────

  @override
  Future<bool> isAuthenticated() async {
    try {
      final token = await _storage.read(key: AppConstants.accessTokenKey);
      return token != null && token.isNotEmpty;
    } catch (e) {
      print('Error checking authentication status: $e');
      return false;
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  Future<void> _persistSession(String token, UserModel user) async {
    await Future.wait([
      _storage.write(key: AppConstants.accessTokenKey, value: token),
      _storage.write(
          key: AppConstants.userKey, value: jsonEncode(user.toJson())),
    ]);
  }

  Failure _mapDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final message = switch (e.type) {
      DioExceptionType.connectionTimeout => 'Connection timed out.',
      DioExceptionType.receiveTimeout => 'Server took too long to respond.',
      DioExceptionType.connectionError =>
        'No internet connection. Check your network.',
      DioExceptionType.badResponse => _extractServerMessage(e.response),
      _ => e.message ?? 'An unexpected network error occurred.',
    };
    return Failure(message, statusCode: statusCode);
  }

  String _extractServerMessage(Response? response) {
    try {
      final body = response?.data as Map<String, dynamic>?;
      return body?['error'] as String? ??
          body?['message'] as String? ??
          'Server error (${response?.statusCode}).';
    } catch (_) {
      return 'Server error (${response?.statusCode}).';
    }
  }
}

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';

/// Injects the JWT `Authorization` header into every request and handles
/// 401 responses gracefully (clears stored token so app can redirect to login).
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _storage.read(key: AppConstants.accessTokenKey);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      debugPrint('❌ AuthInterceptor: Error reading token: $e');
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Token expired or invalid — clear it so the app redirects to login.
      // We don't await here because onError is void, but we catch errors
      // to prevent unhandled exceptions (like OperationError on Web).
      _storage.delete(key: AppConstants.accessTokenKey).catchError((e) {
        debugPrint('❌ AuthInterceptor: Error deleting token: $e');
      });
    }
    handler.next(err);
  }
}

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/claim_entity.dart';
import '../../domain/repositories/claims_repository.dart';
import '../models/claim_model.dart';

class ClaimsRepositoryImpl implements ClaimsRepository {
  ClaimsRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Either<Failure, ClaimEntity>> submitClaim({
    required String itemId,
    required String proof,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/claims',
        data: {
          'item_id': itemId,
          'proof': proof,
        },
      );
      final data = response.data;
      final body = data is Map ? data : <String, dynamic>{};
      final isSuccess = body['success'] == true ||
          (response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300);

      if (isSuccess) {
        final resultData = (body['data'] ?? body) as Map<String, dynamic>;
        return Right(ClaimModel.fromJson(resultData));
      }
      return Left(Failure(body['error']?.toString() ??
          body['message']?.toString() ??
          'Failed to submit claim.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ClaimEntity>>> getMyClaims() async {
    try {
      final response = await _dio.get<dynamic>('/api/claims?type=made');
      final data = response.data;
      if (data == null) return const Right([]);

      final body = data is Map ? data : <String, dynamic>{};
      final isSuccess = body['success'] == true ||
          (response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300);

      if (isSuccess) {
        final resultData = (body['data'] ?? body);
        final claimsList = resultData is List ? resultData : [];
        final claims = claimsList
            .map((e) => ClaimModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return Right(claims);
      }
      return Left(Failure(body['error']?.toString() ??
          body['message']?.toString() ??
          'Failed to load your claims.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ClaimEntity>>> getIncomingClaims() async {
    try {
      final response = await _dio.get<dynamic>('/api/claims?type=received');
      final data = response.data;
      if (data == null) return const Right([]);

      final body = data is Map ? data : <String, dynamic>{};
      final isSuccess = body['success'] == true ||
          (response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300);

      if (isSuccess) {
        final resultData = (body['data'] ?? body);
        final claimsList = resultData is List ? resultData : [];
        final claims = claimsList
            .map((e) => ClaimModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return Right(claims);
      }
      return Left(Failure(body['error']?.toString() ??
          body['message']?.toString() ??
          'Failed to load incoming claims.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ClaimEntity>> updateClaimStatus({
    required String claimId,
    required ClaimStatus status,
    String? feedback,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(
        '/api/claims/$claimId',
        data: {
          'status': status.toJson(),
          if (feedback != null) 'owner_feedback': feedback,
        },
      );
      final data = response.data;
      final body = data is Map ? data : <String, dynamic>{};
      final isSuccess = body['success'] == true ||
          (response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300);

      if (isSuccess) {
        final resultData = (body['data'] ?? body) as Map<String, dynamic>;
        return Right(ClaimModel.fromJson(resultData));
      }
      return Left(Failure(body['error']?.toString() ??
          body['message']?.toString() ??
          'Failed to update claim status.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  Failure _mapDio(DioException e) {
    final statusCode = e.response?.statusCode;
    final message = switch (e.type) {
      DioExceptionType.connectionTimeout => 'Connection timed out.',
      DioExceptionType.receiveTimeout => 'Server took too long to respond.',
      DioExceptionType.connectionError =>
        'No internet connection. Check your network.',
      DioExceptionType.badResponse =>
        _extractMsg(e.response?.data) ?? 'Server error ($statusCode).',
      _ => e.message ?? 'An unexpected error occurred.',
    };
    return Failure(message, statusCode: statusCode);
  }

  String? _extractMsg(dynamic data) {
    try {
      if (data is Map) {
        return data['error']?.toString() ?? data['message']?.toString();
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

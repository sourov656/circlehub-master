import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' as foundation;

import '../../../../core/error/failure.dart';
import '../../domain/entities/home_data.dart';
import '../../domain/entities/item_entity.dart';
import '../../domain/repositories/items_repository.dart';
import '../models/home_data_model.dart';
import '../models/item_model.dart';

class ItemsRepositoryImpl implements ItemsRepository {
  ItemsRepositoryImpl(this._dio);

  final Dio _dio;

  // ─── Home Data ────────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, HomeData>> getHomeData({int limit = 5}) async {
    try {
      foundation.debugPrint('GET /api/home');
      final response = await _dio.get<dynamic>(
        '/api/home',
        queryParameters: {'limit': limit},
      );
      foundation.debugPrint('Home Response Status: ${response.statusCode}');

      final data = response.data;
      if (data == null) {
        return Left(Failure('Empty response from server.'));
      }

      final body = data is Map ? data : <String, dynamic>{};
      final isSuccess = body['success'] == true ||
          (response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300);

      if (isSuccess) {
        final resultData = (body['data'] ?? body) as Map<String, dynamic>;
        return Right(HomeDataModel.fromJson(resultData));
      }
      return Left(Failure(
          body['error']?.toString() ?? body['message']?.toString() ?? 'Failed to load home data.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ItemEntity>>> getMyItems() async {
    try {
      final response = await _dio.get<dynamic>('/api/items/me');
      final data = response.data;
      if (data == null) {
        return const Right([]);
      }

      final body = data is Map ? data : <String, dynamic>{};
      final isSuccess = body['success'] == true ||
          (response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300);

      if (isSuccess) {
        final resultData = (body['data'] ?? body);
        final itemsList = resultData is List ? resultData : [];

        final items = itemsList
            .map((e) => ItemModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return Right(items);
      }
      return Left(Failure(body['error']?.toString() ??
          body['message']?.toString() ??
          'Failed to load your items.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── List Items ───────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, PaginatedItems>> getItems({
    required String type,
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    String? date,
    String? location,
  }) async {
    try {
      foundation.debugPrint('GET /api/items/$type');
      final response = await _dio.get<dynamic>(
        '/api/items/$type',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (search != null && search.isNotEmpty) 'search': search,
          if (category != null && category.isNotEmpty) 'category': category,
          if (date != null && date.isNotEmpty) 'date': date,
          if (location != null && location.isNotEmpty) 'location': location,
        },
      );
      foundation.debugPrint('Items Response Status: ${response.statusCode}');

      final data = response.data;
      if (data == null) {
        return Left(Failure('Empty response from server.'));
      }

      final body = data is Map ? data : <String, dynamic>{};
      final isSuccess = body['success'] == true ||
          (response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300);

      if (isSuccess) {
        final resultData = (body['data'] ?? body) as Map<String, dynamic>;
        final rawItems = resultData['items'] ?? resultData['data'];
        final itemsList = rawItems is List ? rawItems : [];

        final items = itemsList
            .map((e) => ItemModel.fromJson(e as Map<String, dynamic>, type))
            .toList();

        final pagination =
            (resultData['pagination'] as Map<String, dynamic>?) ?? {};

        return Right(PaginatedItems(
          items: items,
          total: (pagination['total'] as num?)?.toInt() ?? items.length,
          page: (pagination['page'] as num?)?.toInt() ?? page,
          pages: (pagination['pages'] as num?)?.toInt() ?? 1,
        ));
      }
      return Left(Failure(
          body['error']?.toString() ?? body['message']?.toString() ?? 'Failed to load items.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── Single Item ──────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, ItemEntity>> getItem(String id, String type) async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/api/items/$type/$id');
      final body = response.data!;
      if (body['success'] == true ||
          (response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300)) {
        final resultData = (body['data'] ?? body) as Map<String, dynamic>;
        return Right(ItemModel.fromJson(resultData, type));
      }
      return Left(Failure(body['error'] as String? ??
          body['message'] as String? ??
          'Item not found.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ItemEntity>> createItem(
      Map<String, dynamic> data) async {
    try {
      final type = data['type'] as String? ?? 'lost';
      final response =
          await _dio.post<Map<String, dynamic>>('/api/items/$type', data: data);
      final body = response.data!;
      if (body['success'] == true || response.statusCode == 201) {
        final resultData = (body['data'] ?? body) as Map<String, dynamic>;
        return Right(ItemModel.fromJson(resultData));
      }
      return Left(Failure(body['error'] as String? ??
          body['message'] as String? ??
          'Failed to create item report.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ItemEntity>> updateItem(
      String id, String type, Map<String, dynamic> data) async {
    try {
      final response =
          await _dio.patch<Map<String, dynamic>>('/api/items/$type/$id', data: data);
      final body = response.data!;
      if (body['success'] == true || response.statusCode == 200) {
        final resultData = (body['data'] ?? body) as Map<String, dynamic>;
        return Right(ItemModel.fromJson(resultData));
      }
      return Left(Failure(body['error'] as String? ??
          body['message'] as String? ??
          'Failed to update item report.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteItem(String id, String type) async {
    try {
      final response = await _dio.delete<Map<String, dynamic>>('/api/items/$type/$id');
      final body = response.data!;
      if (body['success'] == true || response.statusCode == 200) {
        return const Right(null);
      }
      return Left(Failure(body['error'] as String? ??
          body['message'] as String? ??
          'Failed to delete item report.'));
    } on DioException catch (e) {
      return Left(_mapDio(e));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ─── Error Mapping ────────────────────────────────────────────────────────

  Failure _mapDio(DioException e) {
    final statusCode = e.response?.statusCode;
    final message = switch (e.type) {
      DioExceptionType.connectionTimeout => 'Connection timed out.',
      DioExceptionType.receiveTimeout => 'Server took too long to respond.',
      DioExceptionType.connectionError =>
        'No internet connection. Check your network.',
      DioExceptionType.badResponse =>
        _extractMsg(e.response?.data) ??
            'Server error ($statusCode).',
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

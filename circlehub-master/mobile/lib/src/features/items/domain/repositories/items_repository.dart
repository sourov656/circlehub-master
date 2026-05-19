import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/home_data.dart';
import '../entities/item_entity.dart';

abstract interface class ItemsRepository {
  /// Fetches home page stats + recent activity.
  Future<Either<Failure, HomeData>> getHomeData({int limit = 5});

  /// Fetches items reported by the current user.
  Future<Either<Failure, List<ItemEntity>>> getMyItems();

  /// Fetches paginated items by type, with optional search/category filters.
  Future<Either<Failure, PaginatedItems>> getItems({
    required String type,
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    String? date,
    String? location,
  });

  /// Fetches a single item by [id] and [type].
  Future<Either<Failure, ItemEntity>> getItem(String id, String type);

  /// Creates a new item report.
  Future<Either<Failure, ItemEntity>> createItem(Map<String, dynamic> data);

  /// Updates an existing item report.
  Future<Either<Failure, ItemEntity>> updateItem(
      String id, String type, Map<String, dynamic> data);

  /// Deletes an item report.
  Future<Either<Failure, void>> deleteItem(String id, String type);
}

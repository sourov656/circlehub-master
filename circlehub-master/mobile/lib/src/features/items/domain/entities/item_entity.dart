import 'package:equatable/equatable.dart';

/// Domain entity for a single Lost / Found / Share item.
class ItemEntity extends Equatable {
  const ItemEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.location,
    required this.category,
    required this.status,
    required this.createdAt,
    this.images = const [],
    this.reportedBy,
    this.reportedByName,
    this.reportedByEmail,
    this.reportedByPhone,
    this.reportedByAvatar,
    this.claimsCount = 0,
    this.dateLost,
    this.dateFound,
    this.rewardAmount,
    this.offerType,
    this.price,
    this.condition,
    this.views = 0,
  });

  final String id;

  /// 'lost' | 'found' | 'share'
  final String type;
  final String title;
  final String description;
  final String location;
  final String category;

  /// 'active' | 'claimed' | 'resolved' | 'available'
  final String status;
  final DateTime createdAt;

  /// Base64 data URIs or remote URLs.
  final List<String> images;

  final String? reportedBy;
  final String? reportedByName;
  final String? reportedByEmail;
  final String? reportedByPhone;
  final String? reportedByAvatar;
  final int claimsCount;

  // Specific fields
  final DateTime? dateLost;
  final DateTime? dateFound;
  final double? rewardAmount;
  final String? offerType; // 'free' | 'sale'
  final double? price;
  final String? condition;
  final int views;

  String get firstImage => images.isNotEmpty ? images.first : '';
  bool get hasImage => images.isNotEmpty;
  bool get isActive => status == 'active' || status == 'available';

  @override
  List<Object?> get props => [
        id,
        type,
        title,
        description,
        location,
        category,
        status,
        createdAt,
        images,
        reportedBy,
        reportedByName,
        reportedByEmail,
        reportedByPhone,
        reportedByAvatar,
        claimsCount,
        dateLost,
        dateFound,
        rewardAmount,
        offerType,
        price,
        condition,
        views,
      ];
}

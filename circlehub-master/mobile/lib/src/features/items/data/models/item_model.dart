import '../../domain/entities/item_entity.dart';

class ItemModel extends ItemEntity {
  const ItemModel({
    required super.id,
    required super.type,
    required super.title,
    required super.description,
    required super.location,
    required super.category,
    required super.status,
    required super.createdAt,
    super.images,
    super.reportedBy,
    super.reportedByName,
    super.reportedByEmail,
    super.reportedByPhone,
    super.reportedByAvatar,
    super.claimsCount,
    super.dateLost,
    super.dateFound,
    super.rewardAmount,
    super.offerType,
    super.price,
    super.condition,
    super.views,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json, [String? typeOverride]) {
    // Images can be a List of strings, a single string 'image_url', or null.
    List<String> parseImages(Map<String, dynamic> json) {
      final rawImages = json['images'];
      if (rawImages is List) return rawImages.map((e) => e.toString()).toList();
      
      final imageUrl = json['image_url'];
      if (imageUrl != null && imageUrl.toString().isNotEmpty) {
        return [imageUrl.toString()];
      }
      
      return [];
    }

    final profile = json['profile'] as Map<String, dynamic>?;

    return ItemModel(
      id: (json['_id'] ?? json['id'])?.toString() ?? '',
      type: typeOverride ?? json['type']?.toString() ?? 'lost',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      category: json['category']?.toString() ?? 'other',
      status: json['status']?.toString() ?? 'active',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      images: parseImages(json),
      reportedBy: (json['user_id'] ?? json['reported_by'] ?? profile?['id'])?.toString(),
      reportedByName: (profile?['name'] ?? json['reported_by_name'] ?? json['user']?['name'])?.toString(),
      reportedByEmail: (profile?['email'] ?? json['reported_by_email'])?.toString(),
      reportedByPhone: (profile?['phone'] ?? json['reported_by_phone'])?.toString(),
      reportedByAvatar: (profile?['avatar_url'] ?? json['reported_by_avatar'])?.toString(),
      claimsCount: (json['claims_count'] as num?)?.toInt() ?? 0,
      dateLost: json['date_lost'] != null ? DateTime.tryParse(json['date_lost'].toString()) : null,
      dateFound: json['date_found'] != null ? DateTime.tryParse(json['date_found'].toString()) : null,
      rewardAmount: (json['reward_amount'] as num?)?.toDouble(),
      offerType: json['offer_type']?.toString(),
      price: (json['price'] as num?)?.toDouble(),
      condition: json['condition']?.toString(),
      views: (json['views'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'description': description,
        'location': location,
        'category': category,
        'status': status,
        'created_at': createdAt.toIso8601String(),
        'images': images,
        'reported_by': reportedBy,
        'reported_by_name': reportedByName,
        'reported_by_email': reportedByEmail,
        'reported_by_phone': reportedByPhone,
        'reported_by_avatar': reportedByAvatar,
        'claims_count': claimsCount,
        'date_lost': dateLost?.toIso8601String(),
        'date_found': dateFound?.toIso8601String(),
        'reward_amount': rewardAmount,
        'offer_type': offerType,
        'price': price,
        'condition': condition,
        'views': views,
      };
}

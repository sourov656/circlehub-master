import '../../domain/entities/claim_entity.dart';

class ClaimModel extends ClaimEntity {
  const ClaimModel({
    required super.id,
    required super.itemId,
    required super.itemTitle,
    required super.claimantId,
    required super.claimantName,
    required super.proof,
    required super.status,
    required super.createdAt,
    super.ownerFeedback,
  });

  factory ClaimModel.fromJson(Map<String, dynamic> json) {
    return ClaimModel(
      id: json['id']?.toString() ?? '',
      itemId: json['item_id']?.toString() ?? '',
      itemTitle: json['item_title']?.toString() ?? json['item']?['title']?.toString() ?? '',
      claimantId: json['claimant_id']?.toString() ?? json['user_id']?.toString() ?? '',
      claimantName: json['claimant_name']?.toString() ?? json['user']?['name']?.toString() ?? '',
      proof: json['proof']?.toString() ?? '',
      status: ClaimStatus.fromString(json['status']?.toString() ?? 'pending'),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      ownerFeedback: json['owner_feedback']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'item_id': itemId,
        'proof': proof,
        'status': status.toJson(),
        'owner_feedback': ownerFeedback,
      };
}

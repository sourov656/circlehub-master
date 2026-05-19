import 'package:equatable/equatable.dart';

enum ClaimStatus {
  pending,
  approved,
  rejected;

  static ClaimStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return ClaimStatus.approved;
      case 'rejected':
        return ClaimStatus.rejected;
      default:
        return ClaimStatus.pending;
    }
  }

  String toJson() => name;
}

class ClaimEntity extends Equatable {
  const ClaimEntity({
    required this.id,
    required this.itemId,
    required this.itemTitle,
    required this.claimantId,
    required this.claimantName,
    required this.proof,
    required this.status,
    required this.createdAt,
    this.ownerFeedback,
  });

  final String id;
  final String itemId;
  final String itemTitle;
  final String claimantId;
  final String claimantName;
  final String proof;
  final ClaimStatus status;
  final DateTime createdAt;
  final String? ownerFeedback;

  @override
  List<Object?> get props => [
        id,
        itemId,
        itemTitle,
        claimantId,
        claimantName,
        proof,
        status,
        createdAt,
        ownerFeedback,
      ];
}

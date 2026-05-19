import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../entities/claim_entity.dart';

abstract interface class ClaimsRepository {
  /// Submits a new claim for a found item.
  Future<Either<Failure, ClaimEntity>> submitClaim({
    required String itemId,
    required String proof,
  });

  /// Fetches claims submitted by the current user.
  Future<Either<Failure, List<ClaimEntity>>> getMyClaims();

  /// Fetches claims received for items reported by the current user.
  Future<Either<Failure, List<ClaimEntity>>> getIncomingClaims();

  /// Updates the status of a claim (Approve/Reject).
  Future<Either<Failure, ClaimEntity>> updateClaimStatus({
    required String claimId,
    required ClaimStatus status,
    String? feedback,
  });
}

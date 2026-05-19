import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_provider.dart';
import '../../data/repositories/claims_repository_impl.dart';
import '../../domain/entities/claim_entity.dart';
import '../../domain/repositories/claims_repository.dart';

final claimsRepositoryProvider = Provider<ClaimsRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ClaimsRepositoryImpl(dio);
});

final myClaimsProvider =
    StateNotifierProvider<MyClaimsNotifier, AsyncValue<List<ClaimEntity>>>((ref) {
  final repository = ref.watch(claimsRepositoryProvider);
  return MyClaimsNotifier(repository);
});

class MyClaimsNotifier extends StateNotifier<AsyncValue<List<ClaimEntity>>> {
  MyClaimsNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchClaims();
  }

  final ClaimsRepository _repository;

  Future<void> fetchClaims() async {
    state = const AsyncValue.loading();
    final result = await _repository.getMyClaims();
    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (claims) => state = AsyncValue.data(claims),
    );
  }

  Future<void> submitClaim(String itemId, String proof) async {
    final result = await _repository.submitClaim(itemId: itemId, proof: proof);
    result.fold(
      (failure) => null, // Handle in UI
      (newClaim) {
        final currentClaims = state.value ?? [];
        state = AsyncValue.data([newClaim, ...currentClaims]);
      },
    );
  }
}

final incomingClaimsProvider =
    StateNotifierProvider<IncomingClaimsNotifier, AsyncValue<List<ClaimEntity>>>((ref) {
  final repository = ref.watch(claimsRepositoryProvider);
  return IncomingClaimsNotifier(repository);
});

class IncomingClaimsNotifier extends StateNotifier<AsyncValue<List<ClaimEntity>>> {
  IncomingClaimsNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchClaims();
  }

  final ClaimsRepository _repository;

  Future<void> fetchClaims() async {
    state = const AsyncValue.loading();
    final result = await _repository.getIncomingClaims();
    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (claims) => state = AsyncValue.data(claims),
    );
  }

  Future<void> updateStatus(String claimId, ClaimStatus status, {String? feedback}) async {
    final result = await _repository.updateClaimStatus(
      claimId: claimId,
      status: status,
      feedback: feedback,
    );
    result.fold(
      (failure) => null, // Handle in UI
      (updatedClaim) {
        final currentClaims = state.value ?? [];
        state = AsyncValue.data(
          currentClaims.map((c) => c.id == claimId ? updatedClaim : c).toList(),
        );
      },
    );
  }
}

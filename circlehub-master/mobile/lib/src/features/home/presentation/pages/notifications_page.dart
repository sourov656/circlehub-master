import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../claims/presentation/providers/claims_provider.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claimsAsync = ref.watch(incomingClaimsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: claimsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (claims) {
          final pendingClaims = claims.where((c) => c.status.name == 'pending').toList();
          
          if (pendingClaims.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none_rounded, size: 64, color: AppColors.lightTextHint),
                  SizedBox(height: 16),
                  Text('No new notifications'),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: pendingClaims.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final claim = pendingClaims[index];
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.flag_rounded, color: Colors.white, size: 20),
                ),
                title: Text('New claim for ${claim.itemTitle}'),
                subtitle: Text('${claim.claimantName} has submitted a claim.'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  // Navigate to incoming claims or show review dialog
                  // For now, let's just go to incoming claims
                },
              );
            },
          );
        },
      ),
    );
  }
}

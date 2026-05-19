import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../items/domain/entities/item_entity.dart';
import '../../../items/presentation/providers/items_provider.dart';
import '../../../../shared/widgets/shimmer_widgets.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider).valueOrNull;
    final user = authState is AuthStateAuthenticated ? authState.user : null;
    final myItemsAsync = ref.watch(myItemsProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            onPressed: () => _showLogoutDialog(context, ref),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myItemsProvider.future),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── User Info ───────────────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        user.name[0].toUpperCase(),
                        style: const TextStyle(
                            fontSize: 40,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                    const SizedBox(height: 16),
                    Text(user.name, style: theme.textTheme.headlineMedium),
                    Text(user.email,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.lightTextHint,
                        )),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // ─── Stats ───────────────────────────────────────────────────
              Row(
                children: [
                  _ProfileStat(
                    label: 'Reported',
                    value: myItemsAsync.when(
                      data: (items) => '${items.length}',
                      loading: () => '...',
                      error: (_, __) => '0',
                    ),
                    icon: Icons.assignment_outlined,
                  ),
                  const SizedBox(width: 16),
                  const _ProfileStat(
                    label: 'Joined',
                    value: 'May 2024',
                    icon: Icons.calendar_today_outlined,
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // ─── Claim Management ──────────────────────────────────────────
              Text('Claim Management', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              _ClaimActionCard(
                title: 'My Claims',
                subtitle: 'Claims you have submitted',
                icon: Icons.flag_outlined,
                onTap: () => context.push(AppRoutes.myClaims),
              ),
              const SizedBox(height: 12),
              _ClaimActionCard(
                title: 'Incoming Claims',
                subtitle: 'Review claims for your items',
                icon: Icons.move_to_inbox_outlined,
                onTap: () => context.push(AppRoutes.incomingClaims),
              ),

              if (user.isAdmin) ...[
                const SizedBox(height: 40),
                Text('Administration', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 16),
                _ClaimActionCard(
                  title: 'Admin Dashboard',
                  subtitle: 'Analytics, Users & Moderation',
                  icon: Icons.admin_panel_settings_outlined,
                  onTap: () => context.push(AppRoutes.adminDashboard),
                ),
              ],

              const SizedBox(height: 40),

              // ─── My Items ────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('My Reported Items',
                      style: theme.textTheme.headlineSmall),
                  if (myItemsAsync.hasValue && myItemsAsync.value!.isNotEmpty)
                    Text('${myItemsAsync.value!.length} items',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.lightTextHint,
                        )),
                ],
              ),
              const SizedBox(height: 16),

              myItemsAsync.when(
                data: (items) => items.isEmpty
                    ? const _EmptyMyItems()
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) => _MyItemTile(
                          item: items[i],
                          onDelete: () => _confirmDelete(context, ref, items[i]),
                          onTap: () => context.push('${AppRoutes.itemDetail}/${items[i].type}/${items[i].id}'),
                        ),
                      ),
                loading: () => const _MyItemsShimmer(),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).logout();
            },
            child: const Text('Logout', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, ItemEntity item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Report'),
        content: Text('Are you sure you want to delete "${item.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final result = await ref.read(itemsRepositoryProvider).deleteItem(item.id, item.type);
      result.fold(
        (failure) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: AppColors.danger),
        ),
        (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Item deleted successfully')),
          );
          ref.invalidate(myItemsProvider);
        },
      );
    }
  }
}

class _ClaimActionCard extends StatelessWidget {
  const _ClaimActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.lightTextHint)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: AppColors.lightTextHint),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label,
                style: const TextStyle(fontSize: 12, color: AppColors.lightTextHint)),
          ],
        ),
      ),
    );
  }
}

class _MyItemTile extends StatelessWidget {
  const _MyItemTile({
    required this.item,
    required this.onDelete,
    required this.onTap,
  });

  final ItemEntity item;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final typeColor = switch (item.type) {
      'lost' => AppColors.danger,
      'found' => AppColors.success,
      _ => AppColors.info,
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 60,
                height: 60,
                child: item.images.isNotEmpty
                    ? Image.network(item.images.first, fit: BoxFit.cover)
                    : Container(color: AppColors.lightBorder, child: const Icon(Icons.image_outlined)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: typeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      item.type.toUpperCase(),
                      style: TextStyle(
                          color: typeColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.danger, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.05, end: 0);
  }
}

class _EmptyMyItems extends StatelessWidget {
  const _EmptyMyItems();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: const Column(
        children: [
          Icon(Icons.post_add_rounded, size: 48, color: AppColors.lightBorder),
          SizedBox(height: 16),
          Text('You haven\'t reported any items yet.'),
        ],
      ),
    );
  }
}

class _MyItemsShimmer extends StatelessWidget {
  const _MyItemsShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (_) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ShimmerBox(
              width: double.infinity, height: 84, borderRadius: AppTheme.radiusMd),
        ),
      ),
    );
  }
}

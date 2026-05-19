import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../items/domain/entities/home_data.dart';
import '../../../items/presentation/providers/items_provider.dart';
import '../../../../shared/widgets/shimmer_widgets.dart';
import '../../../claims/presentation/providers/claims_provider.dart';
import '../../../claims/domain/entities/claim_entity.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider).valueOrNull;
    final user =
        authState is AuthStateAuthenticated ? authState.user : null;
    final homeAsync = ref.watch(homeDataProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.black12, width: 0.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Image.asset(
                  'assets/logo/logo.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text('CircleHub'),
          ],
        ),
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final claimsAsync = ref.watch(incomingClaimsProvider);
              final count = claimsAsync.valueOrNull
                      ?.where((c) => c.status == ClaimStatus.pending)
                      .length ??
                  0;

              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded),
                    onPressed: () => context.push(AppRoutes.notifications),
                  ),
                  if (count > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.danger,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => context.push(user != null ? AppRoutes.profile : AppRoutes.login),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary,
                child: user != null
                    ? Text(
                        user.name.isNotEmpty == true
                            ? user.name[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700),
                      )
                    : const Icon(Icons.login_rounded, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(homeDataProvider.future),
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Welcome Banner ─────────────────────────────────────────
              _WelcomeBanner(
                name: user?.name.split(' ').first ?? 'there',
                isGuest: user == null,
              ),

              const SizedBox(height: 20),

              // ─── Stats Row ───────────────────────────────────────────────
              homeAsync.when(
                loading: () => const _StatsShimmer(),
                error: (e, _) => const SizedBox.shrink(),
                data: (data) => _StatsRow(stats: data.stats),
              ),

              const SizedBox(height: 24),

              // ─── Quick Actions ───────────────────────────────────────────
              const _QuickActions(),

              const SizedBox(height: 24),

              // ─── Lost Items ──────────────────────────────────────────────
              _SectionHeader(
                title: 'Lost Items',
                icon: Icons.search_off_rounded,
                iconColor: AppColors.danger,
                onViewAll: () =>
                    context.go(AppRoutes.itemsList, extra: 'lost'),
              ),
              const SizedBox(height: 12),
              homeAsync.when(
                loading: () => const _HorizontalShimmer(),
                error: (_, __) => const _ErrorPlaceholder(),
                data: (data) => _HorizontalItemScroll(
                  items: data.lostItems,
                  emptyLabel: 'No lost items reported recently.',
                  onTap: (id, type) =>
                      context.push('${AppRoutes.itemDetail}/$type/$id'),
                ),
              ),

              const SizedBox(height: 24),

              // ─── Found Items ─────────────────────────────────────────────
              _SectionHeader(
                title: 'Found Items',
                icon: Icons.check_circle_outline_rounded,
                iconColor: AppColors.success,
                onViewAll: () =>
                    context.go(AppRoutes.itemsList, extra: 'found'),
              ),
              const SizedBox(height: 12),
              homeAsync.when(
                loading: () => const _HorizontalShimmer(),
                error: (_, __) => const _ErrorPlaceholder(),
                data: (data) => _HorizontalItemScroll(
                  items: data.foundItems,
                  emptyLabel: 'No found items reported recently.',
                  onTap: (id, type) =>
                      context.push('${AppRoutes.itemDetail}/$type/$id'),
                ),
              ),

              const SizedBox(height: 24),

              // ─── Shared Items ─────────────────────────────────────────────
              _SectionHeader(
                title: 'Shared Items',
                icon: Icons.volunteer_activism_rounded,
                iconColor: AppColors.info,
                onViewAll: () =>
                    context.go(AppRoutes.itemsList, extra: 'share'),
              ),
              const SizedBox(height: 12),
              homeAsync.when(
                loading: () => const _HorizontalShimmer(),
                error: (_, __) => const _ErrorPlaceholder(),
                data: (data) => _HorizontalItemScroll(
                  items: data.sharedItems,
                  emptyLabel: 'No shared items recently.',
                  onTap: (id, type) =>
                      context.push('${AppRoutes.itemDetail}/$type/$id'),
                ),
              ),

              const SizedBox(height: 24),

              // ─── Recent Activity ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('Recent Activity',
                    style: theme.textTheme.headlineSmall),
              ),
              const SizedBox(height: 12),
              homeAsync.when(
                loading: () => const _ActivityShimmer(),
                error: (_, __) => const _ErrorPlaceholder(),
                data: (data) => data.recentActivity.isEmpty
                    ? const _EmptyActivity()
                    : ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: data.recentActivity
                            .take(6)
                            .length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (_, i) => _ActivityTile(
                          item: data.recentActivity[i],
                          isDark: isDark,
                          onTap: () => context.push(
                              '${AppRoutes.itemDetail}/${data.recentActivity[i].type}/${data.recentActivity[i].id}'),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.reportItem),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Post',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

}

// ─── Welcome Banner ────────────────────────────────────────────────────────────

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.name, this.isGuest = false});

  final String name;
  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isGuest ? 'Welcome to CircleHub! 👋' : 'Hello, $name! 👋',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  isGuest 
                      ? 'Sign in to report or claim items.'
                      : 'Find what you\'ve lost or help others.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                ),
              ],
            ),
          ),
          Opacity(
            opacity: 0.38,
            child: Image.asset(
              'assets/logo/logo.png',
              width: 48,
              height: 48,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }
}

// ─── Stats ─────────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final dynamic stats;

  @override
  Widget build(BuildContext context) {
    final s = stats as dynamic;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
              child: _StatCard(
                  value: '${s.itemsRecovered}',
                  label: 'Recovered',
                  icon: Icons.check_circle_rounded,
                  color: AppColors.success)),
          const SizedBox(width: 10),
          Expanded(
              child: _StatCard(
                  value: '${s.activeUsers}',
                  label: 'Active Users',
                  icon: Icons.people_rounded,
                  color: AppColors.accent)),
          const SizedBox(width: 10),
          Expanded(
              child: _StatCard(
                  value: '${s.successRate.toStringAsFixed(0)}%',
                  label: 'Success',
                  icon: Icons.trending_up_rounded,
                  color: AppColors.warning)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  )),
          Text(label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  )),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.15, end: 0);
  }
}

// ─── Quick Actions ─────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _ActionButton(
              label: 'Lost',
              icon: Icons.search_off_rounded,
              color: AppColors.danger,
              onTap: () => context.push(AppRoutes.reportItem)),
          const SizedBox(width: 10),
          _ActionButton(
              label: 'Found',
              icon: Icons.check_circle_outline_rounded,
              color: AppColors.success,
              onTap: () => context.push(AppRoutes.reportItem)),
          const SizedBox(width: 10),
          _ActionButton(
              label: 'Share',
              icon: Icons.volunteer_activism_rounded,
              color: AppColors.info,
              onTap: () => context.push(AppRoutes.reportItem)),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      )),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.onViewAll,
    this.icon,
    this.iconColor,
  });

  final String title;
  final VoidCallback onViewAll;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(width: 10),
              ],
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
          TextButton(
            onPressed: onViewAll,
            child: const Text('View All'),
          ),
        ],
      ),
    );
  }
}

// ─── Horizontal Scroll of Activity Items (home preview) ───────────────────────

class _HorizontalItemScroll extends StatelessWidget {
  const _HorizontalItemScroll({
    required this.items,
    required this.emptyLabel,
    required this.onTap,
  });

  final List<ActivityItem> items;
  final String emptyLabel;
  final void Function(String id, String type) onTap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(emptyLabel,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.lightTextHint,
                )),
      );
    }
    return SizedBox(
      height: 190,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final item = items[i];
          return GestureDetector(
            onTap: () => onTap(item.id, item.type),
            child: _ActivityPreviewCard(item: item),
          );
        },
      ),
    );
  }
}

class _ActivityPreviewCard extends StatelessWidget {
  const _ActivityPreviewCard({required this.item});

  final ActivityItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final typeColor = switch (item.type) {
      'lost' => AppColors.danger,
      'found' => AppColors.success,
      'share' => AppColors.info,
      _ => AppColors.accent,
    };

    final typeIcon = switch (item.type) {
      'lost' => Icons.search_off_rounded,
      'found' => Icons.check_circle_outline_rounded,
      _ => Icons.volunteer_activism_rounded,
    };

    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder.withValues(alpha: 0.5)
              : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(typeIcon, color: typeColor, size: 18),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: typeColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  item.type.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Icon(Icons.location_on_rounded,
                  size: 12, color: AppColors.lightTextHint),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  item.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.lightTextHint,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            item.time,
            style: theme.textTheme.labelSmall?.copyWith(
              color: typeColor.withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95));
  }
}

// ─── Activity Tile ─────────────────────────────────────────────────────────────

class _ActivityTile extends StatelessWidget {
  const _ActivityTile(
      {required this.item, required this.isDark, required this.onTap});

  final ActivityItem item;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeColor = switch (item.type) {
      'lost' => AppColors.danger,
      'found' => AppColors.success,
      'share' => AppColors.info,
      _ => AppColors.accent,
    };
    final typeIcon = switch (item.type) {
      'lost' => Icons.search_off_rounded,
      'found' => Icons.check_circle_outline_rounded,
      _ => Icons.volunteer_activism_rounded,
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? AppColors.darkBorder.withValues(alpha: 0.5)
                : AppColors.lightBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: typeColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(typeIcon, color: typeColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded,
                          size: 12, color: AppColors.lightTextHint),
                      const SizedBox(width: 4),
                      Text(
                        item.location,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.lightTextHint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.time,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.lightTextHint,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Icon(Icons.chevron_right_rounded,
                    size: 18, color: AppColors.lightTextHint.withValues(alpha: 0.5)),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.05, end: 0);
  }
}

// ─── Bottom Nav ────────────────────────────────────────────────────────────────


// ─── Shimmer & Placeholder helpers ────────────────────────────────────────────

class _StatsShimmer extends StatelessWidget {
  const _StatsShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(
          3,
          (_) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: ShimmerBox(
                  width: double.infinity,
                  height: 88,
                  borderRadius: AppTheme.radiusLg),
            ),
          ),
        ),
      ),
    );
  }
}

class _HorizontalShimmer extends StatelessWidget {
  const _HorizontalShimmer();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 4,
        itemBuilder: (_, __) => const ItemCardShimmer(),
      ),
    );
  }
}

class _ActivityShimmer extends StatelessWidget {
  const _ActivityShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: List.generate(
          4,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ShimmerBox(
                width: double.infinity,
                height: 64,
                borderRadius: AppTheme.radiusMd),
          ),
        ),
      ),
    );
  }
}

class _ErrorPlaceholder extends StatelessWidget {
  const _ErrorPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text('Could not load data. Pull down to refresh.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.danger,
              )),
    );
  }
}

class _EmptyActivity extends StatelessWidget {
  const _EmptyActivity();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.inbox_rounded,
                size: 48, color: AppColors.lightTextHint),
            const SizedBox(height: 8),
            Text('No recent activity.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.lightTextHint,
                    )),
          ],
        ),
      ),
    );
  }
}

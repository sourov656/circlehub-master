import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/router/app_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/shimmer_widgets.dart';
import '../../domain/entities/item_entity.dart';
import '../providers/items_provider.dart';

class ItemDetailPage extends ConsumerWidget {
  const ItemDetailPage({super.key, required this.itemId, required this.itemType});

  final String itemId;
  final String itemType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemAsync = ref.watch(itemDetailProvider((id: itemId, type: itemType)));

    return itemAsync.when(
      loading: () => const _DetailShimmer(),
      error: (e, _) => _ErrorPage(message: e.toString()),
      data: (item) => _DetailContent(item: item),
    );
  }
}

// ─── Full Detail Content ───────────────────────────────────────────────────────

class _DetailContent extends StatefulWidget {
  const _DetailContent({required this.item});

  final ItemEntity item;

  @override
  State<_DetailContent> createState() => _DetailContentState();
}

class _DetailContentState extends State<_DetailContent> {
  int _currentImage = 0;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final typeColor = switch (item.type) {
      'lost' => AppColors.danger,
      'found' => AppColors.success,
      'share' => AppColors.info,
      _ => AppColors.accent,
    };

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        slivers: [
          // ─── Modern App Bar with Images ────────────────────────────────
          SliverAppBar(
            expandedHeight: 350,
            pinned: true,
            stretch: true,
            backgroundColor:
                isDark ? AppColors.darkSurface : AppColors.lightSurface,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'list_${item.id}',
                    child: _ImageViewer(
                      images: item.images,
                      currentIndex: _currentImage,
                      onPageChanged: (i) => setState(() => _currentImage = i),
                    ),
                  ),
                  // Bottom Gradient
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.6),
                          ],
                          stops: const [0.6, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: GestureDetector(
              onTap: () =>
                  context.canPop() ? context.pop() : context.go(AppRoutes.home),
              child: Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
          ),

          // ─── Content ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -30),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge + Views
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Badge(label: item.type.toUpperCase(), color: typeColor),
                        Row(
                          children: [
                            Icon(Icons.visibility_outlined,
                                size: 16, color: AppColors.lightTextHint),
                            const SizedBox(width: 4),
                            Text('${item.views} views',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.lightTextHint,
                                )),
                          ],
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms),

                    const SizedBox(height: 16),

                    // Title
                    Text(item.title,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ))
                        .animate(delay: 100.ms)
                        .fadeIn()
                        .slideX(begin: -0.1, end: 0),

                    const SizedBox(height: 12),

                    // Location Chip
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded,
                            size: 18, color: typeColor),
                        const SizedBox(width: 6),
                        Text(item.location,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: typeColor,
                              fontWeight: FontWeight.w600,
                            )),
                      ],
                    ),

                    const Divider(height: 48, thickness: 1),

                    // Specific Details Grid
                    _DetailsGrid(item: item),

                    const SizedBox(height: 32),

                    // Description Section
                    Text('Description',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        )),
                    const SizedBox(height: 12),
                    Text(
                      item.description,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Reported By Card
                    _UserProfileCard(item: item),

                    const SizedBox(height: 40),

                    // Action Buttons
                    _ActionButtons(item: item, typeColor: typeColor),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── User Profile Card ────────────────────────────────────────────────────────

class _UserProfileCard extends StatelessWidget {
  const _UserProfileCard({required this.item});

  final ItemEntity item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBackground
            : AppColors.accent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.accent.withValues(alpha: 0.1),
                backgroundImage: item.reportedByAvatar != null
                    ? CachedNetworkImageProvider(item.reportedByAvatar!)
                    : null,
                child: item.reportedByAvatar == null
                    ? Text(
                        item.reportedByName?[0].toUpperCase() ?? '?',
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.reportedByName ?? 'Anonymous User',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Reported on ${DateFormat('MMM dd, yyyy').format(item.createdAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.lightTextHint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (item.reportedByEmail != null)
            _ContactRow(
              icon: Icons.email_outlined,
              label: item.reportedByEmail!,
              onTap: () {},
            ),
          if (item.reportedByPhone != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _ContactRow(
                icon: Icons.phone_outlined,
                label: item.reportedByPhone!,
                onTap: () {},
              ),
            ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(width: 12),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

// ─── Details Grid ─────────────────────────────────────────────────────────────

class _DetailsGrid extends StatelessWidget {
  const _DetailsGrid({required this.item});

  final ItemEntity item;

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [];

    // Common fields
    children.add(_DetailItem(
      icon: Icons.category_outlined,
      label: 'Category',
      value: item.category.toUpperCase(),
    ));

    children.add(_DetailItem(
      icon: Icons.info_outline_rounded,
      label: 'Status',
      value: item.status.toUpperCase(),
    ));

    // Type specific fields
    if (item.type == 'lost' && item.dateLost != null) {
      children.add(_DetailItem(
        icon: Icons.calendar_today_rounded,
        label: 'Date Lost',
        value: DateFormat('MMM dd, yyyy').format(item.dateLost!),
      ));
      if (item.rewardAmount != null) {
        children.add(_DetailItem(
          icon: Icons.card_giftcard_rounded,
          label: 'Reward',
          value: '৳${item.rewardAmount?.toInt()}',
          valueColor: AppColors.danger,
        ));
      }
    } else if (item.type == 'found' && item.dateFound != null) {
      children.add(_DetailItem(
        icon: Icons.calendar_today_rounded,
        label: 'Date Found',
        value: DateFormat('MMM dd, yyyy').format(item.dateFound!),
      ));
    } else if (item.type == 'share') {
      if (item.condition != null) {
        children.add(_DetailItem(
          icon: Icons.thumbs_up_down_outlined,
          label: 'Condition',
          value: item.condition!.toUpperCase(),
        ));
      }
      children.add(_DetailItem(
        icon: Icons.payments_outlined,
        label: 'Price',
        value: item.price == null || item.price == 0
            ? 'FREE'
            : '৳${item.price?.toInt()}',
        valueColor: AppColors.success,
      ));
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 20,
      crossAxisSpacing: 20,
      childAspectRatio: 2.5,
      children: children,
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: AppColors.lightTextHint),
            const SizedBox(width: 4),
            Text(label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.lightTextHint,
                )),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

// ─── Image Viewer ──────────────────────────────────────────────────────────────

class _ImageViewer extends StatelessWidget {
  const _ImageViewer({
    required this.images,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final List<String> images;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return Container(
        color: AppColors.darkSurfaceVariant,
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined,
              size: 64, color: Colors.white38),
        ),
      );
    }

    return PageView.builder(
      itemCount: images.length,
      onPageChanged: onPageChanged,
      itemBuilder: (_, i) {
        final src = images[i];
        return InteractiveViewer(
          minScale: 1.0,
          maxScale: 4.0,
          child: CachedNetworkImage(
            imageUrl: src,
            fit: BoxFit.cover,
            placeholder: (_, __) => const Center(
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white54),
            ),
            errorWidget: (_, __, ___) => Container(
              color: AppColors.darkSurfaceVariant,
              child: const Icon(Icons.broken_image_outlined,
                  size: 64, color: Colors.white38),
            ),
          ),
        );
      },
    );
  }
}

// ─── Badge ─────────────────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 12,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

// ─── Action Buttons ────────────────────────────────────────────────────────────

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.item, required this.typeColor});

  final ItemEntity item;
  final Color typeColor;

  @override
  Widget build(BuildContext context) {
    final isClaim = item.type == 'lost' || item.type == 'found';

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: typeColor.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () {
          if (isClaim) {
            context.push(AppRoutes.claimForm, extra: item);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Contact feature coming soon!'),
                backgroundColor: AppColors.primary,
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: typeColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        icon: Icon(isClaim
            ? Icons.verified_user_rounded
            : Icons.chat_bubble_rounded),
        label: Text(
          isClaim ? 'CLAIM THIS ITEM' : 'CONTACT OWNER',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            fontSize: 16,
          ),
        ),
      ).animate(delay: 400.ms).fadeIn().scale(),
    );
  }
}

// ─── Loading / Error ──────────────────────────────────────────────────────────

class _DetailShimmer extends StatelessWidget {
  const _DetailShimmer();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const ShimmerBox(width: double.infinity, height: 350, borderRadius: 0),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(width: 100, height: 32, borderRadius: 16),
                const SizedBox(height: 24),
                const ShimmerBox(width: double.infinity, height: 40),
                const SizedBox(height: 12),
                const ShimmerBox(width: 200, height: 24),
                const SizedBox(height: 48),
                const Row(
                  children: [
                    Expanded(child: ShimmerBox(width: 0, height: 60)),
                    SizedBox(width: 20),
                    Expanded(child: ShimmerBox(width: 0, height: 60)),
                  ],
                ),
                const SizedBox(height: 40),
                const ShimmerBox(width: 150, height: 28),
                const SizedBox(height: 12),
                const ShimmerBox(width: double.infinity, height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorPage extends StatelessWidget {
  const _ErrorPage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.error_outline_rounded,
                    size: 48, color: AppColors.danger),
              ),
              const SizedBox(height: 24),
              Text('Oops! Something went wrong',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      )),
              const SizedBox(height: 12),
              Text(message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.lightTextHint,
                      )),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('GO BACK'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

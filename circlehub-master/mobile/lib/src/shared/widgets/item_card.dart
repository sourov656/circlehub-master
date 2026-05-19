import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../features/items/domain/entities/item_entity.dart';

/// Compact item card used in horizontal scrolling sections on home and listings.
class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.width = 200,
    this.heroTagPrefix = '',
  });

  final ItemEntity item;
  final VoidCallback onTap;
  final double width;
  final String heroTagPrefix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? AppColors.darkBorder.withValues(alpha: 0.5)
                : AppColors.lightBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Image Header ───────────────────────────────────────────
              Stack(
                children: [
                  Hero(
                    tag: '$heroTagPrefix${item.id}',
                    child: _buildImage(context),
                  ),
                  // Gradient Overlay
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.3),
                            Colors.transparent,
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.5),
                          ],
                          stops: const [0.0, 0.3, 0.7, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Type Badge
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _TypeBadge(type: item.type),
                  ),
                  // Status/Price Badge
                  if (item.price != null || item.rewardAmount != null)
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.type == 'share'
                              ? (item.price == 0 || item.price == null
                                  ? 'FREE'
                                  : '৳${item.price?.toInt()}')
                              : '৳${item.rewardAmount?.toInt()}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // ─── Content ───────────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 12,
                            color: isDark
                                ? AppColors.darkTextHint
                                : AppColors.lightTextHint,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? AppColors.darkTextHint
                                    : AppColors.lightTextHint,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Divider
                      Divider(
                        height: 16,
                        thickness: 0.5,
                        color: isDark
                            ? AppColors.darkBorder.withValues(alpha: 0.5)
                            : AppColors.lightBorder,
                      ),
                      // Profile info
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: AppColors.accent.withValues(alpha: 0.1),
                            backgroundImage: item.reportedByAvatar != null
                                ? CachedNetworkImageProvider(
                                    item.reportedByAvatar!)
                                : null,
                            child: item.reportedByAvatar == null
                                ? Text(
                                    item.reportedByName?[0].toUpperCase() ??
                                        '?',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.accent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.reportedByName ?? 'Anonymous',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).moveY(begin: 8, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildImage(BuildContext context) {
    if (item.hasImage) {
      final src = item.firstImage;
      if (src.startsWith('data:image')) {
        return _PlaceholderImage(type: item.type, height: 140);
      }
      return CachedNetworkImage(
        imageUrl: src,
        height: 140,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, __) => _PlaceholderImage(type: item.type, height: 140),
        errorWidget: (_, __, ___) =>
            _PlaceholderImage(type: item.type, height: 140),
      );
    }
    return _PlaceholderImage(type: item.type, height: 140);
  }
}

class _PlaceholderImage extends StatelessWidget {
  const _PlaceholderImage({required this.type, required this.height});

  final String type;
  final double height;

  @override
  Widget build(BuildContext context) {
    final color = _typeColor(type);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
      ),
      child: Center(
        child: Icon(
          _typeIcon(type),
          color: color.withValues(alpha: 0.5),
          size: 40,
        ),
      ),
    );
  }

  Color _typeColor(String type) => switch (type) {
        'lost' => AppColors.danger,
        'found' => AppColors.success,
        'share' => AppColors.info,
        _ => AppColors.accent,
      };

  IconData _typeIcon(String type) => switch (type) {
        'lost' => Icons.search_off_rounded,
        'found' => Icons.check_circle_outline_rounded,
        'share' => Icons.volunteer_activism_rounded,
        _ => Icons.inventory_2_outlined,
      };
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (type) {
      'lost' => ('Lost', AppColors.danger),
      'found' => ('Found', AppColors.success),
      'share' => ('Share', AppColors.info),
      _ => ('Item', AppColors.accent),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 10,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}

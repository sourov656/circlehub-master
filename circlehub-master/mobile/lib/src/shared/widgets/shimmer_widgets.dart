import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Generic shimmer placeholder that matches the shape it's used in.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  final double width;
  final double height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base =
        isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant;
    final highlight =
        isDark ? AppColors.darkBorder : const Color(0xFFEAEEF6);

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: base,
          borderRadius:
              BorderRadius.circular(borderRadius ?? AppTheme.radiusMd),
        ),
      ),
    );
  }
}

/// Shimmer placeholder for an item card (used in horizontal + grid lists).
class ItemCardShimmer extends StatelessWidget {
  const ItemCardShimmer({super.key, this.width = 180});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: width, height: 130, borderRadius: AppTheme.radiusLg),
          const SizedBox(height: 8),
          ShimmerBox(width: width * 0.8, height: 14),
          const SizedBox(height: 6),
          ShimmerBox(width: width * 0.5, height: 12),
        ],
      ),
    );
  }
}

/// Shimmer for a stat card.
class StatCardShimmer extends StatelessWidget {
  const StatCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerBox(width: double.infinity, height: 88);
  }
}

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_colors.dart';
import '../constants/app_constants.dart';

/// Shimmer loading skeleton
class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonLoader({
    Key? key,
    required this.width,
    required this.height,
    this.borderRadius = AppConstants.radiusM,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Card skeleton loader
class CardSkeleton extends StatelessWidget {
  const CardSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonLoader(width: double.infinity, height: 120),
          const SizedBox(height: AppConstants.spacingM),
          const SkeletonLoader(width: 200, height: 20),
          const SizedBox(height: AppConstants.spacingS),
          const SkeletonLoader(width: 150, height: 16),
          const SizedBox(height: AppConstants.spacingM),
          Row(
            children: [
              const SkeletonLoader(width: 80, height: 32),
              const SizedBox(width: AppConstants.spacingS),
              const SkeletonLoader(width: 80, height: 32),
            ],
          ),
        ],
      ),
    );
  }
}

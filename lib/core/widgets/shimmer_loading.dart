import 'package:shimmer/shimmer.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

/// Shimmer loading placeholder for content that's loading.
/// Creates a skeleton UI effect.
class ShimmerLoading extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const ShimmerLoading({
    super.key,
    this.width,
    this.height = 20,
    this.borderRadius = AppDimensions.radiusMedium,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceLight,
      highlightColor: AppColors.surfaceElevated,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  /// Creates a shimmer card placeholder
  static Widget card({double height = 100}) {
    return ShimmerLoading(
      width: double.infinity,
      height: height,
      borderRadius: AppDimensions.radiusLarge,
    );
  }

  /// Creates a shimmer text line placeholder
  static Widget textLine({double width = 200, double height = 16}) {
    return ShimmerLoading(
      width: width,
      height: height,
      borderRadius: 4,
    );
  }

  /// Creates a shimmer list placeholder with multiple lines
  static Widget list({int itemCount = 3, double itemHeight = 80}) {
    return Column(
      children: List.generate(itemCount, (index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.spacing12),
          child: ShimmerLoading(
            width: double.infinity,
            height: itemHeight,
            borderRadius: AppDimensions.radiusLarge,
          ),
        );
      }),
    );
  }
}

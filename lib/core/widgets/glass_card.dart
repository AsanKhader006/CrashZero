import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

/// Glassmorphism card with frosted glass effect.
///
/// Used for all elevated surfaces in the app —
/// quick-action cards, service details, info panels.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final Color? borderColor;
  final Color? backgroundColor;
  final double? blurSigma;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.borderColor,
    this.backgroundColor,
    this.blurSigma,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(
        borderRadius ?? AppDimensions.radiusLarge,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: blurSigma ?? AppDimensions.blurSigma,
          sigmaY: blurSigma ?? AppDimensions.blurSigma,
        ),
        child: Container(
          width: width,
          height: height,
          padding: padding ?? const EdgeInsets.all(AppDimensions.spacing16),
          decoration: BoxDecoration(
            color: backgroundColor ?? AppColors.surface.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(
              borderRadius ?? AppDimensions.radiusLarge,
            ),
            border: Border.all(
              color: borderColor ?? AppColors.border,
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );

    if (margin != null) {
      return Padding(
        padding: margin!,
        child: onTap != null
            ? _buildTappable(card)
            : card,
      );
    }

    return onTap != null ? _buildTappable(card) : card;
  }

  Widget _buildTappable(Widget child) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(
          borderRadius ?? AppDimensions.radiusLarge,
        ),
        splashColor: AppColors.primary.withValues(alpha: 0.1),
        highlightColor: AppColors.primary.withValues(alpha: 0.05),
        child: child,
      ),
    );
  }
}

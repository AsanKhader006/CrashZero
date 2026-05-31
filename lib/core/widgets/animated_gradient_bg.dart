import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Animated gradient background with subtle shifting colors.
/// Creates a premium feel for the app.
class AnimatedGradientBg extends StatefulWidget {
  final Widget child;
  final List<Color>? colors;

  const AnimatedGradientBg({
    super.key,
    required this.child,
    this.colors,
  });

  @override
  State<AnimatedGradientBg> createState() => _AnimatedGradientBgState();
}

class _AnimatedGradientBgState extends State<AnimatedGradientBg>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment(
                0.5 + 0.5 * _controller.value,
                1.0,
              ),
              colors: widget.colors ?? [
                AppColors.background,
                Color.lerp(
                  AppColors.background,
                  AppColors.primary.withValues(alpha: 0.05),
                  _controller.value,
                )!,
                AppColors.background,
              ],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

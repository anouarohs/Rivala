import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';

class ShimmerCard extends StatelessWidget {
  const ShimmerCard({
    super.key,
    this.height = 80,
    this.width = double.infinity,
    this.margin,
    this.borderRadius = 16,
  });

  final double height;
  final double width;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: width,
        height: height,
        margin: margin ?? const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface3,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ).animate(onPlay: (controller) => controller.repeat()).shimmer(
            duration: 1500.ms,
            color: Colors.white.withValues(alpha: 0.06),
          ),
    );
  }
}

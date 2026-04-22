import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// Rivala premium glass card — iOS 26 liquid glass aesthetic.
/// Three levels of depth via [level] param.
enum ArenaCardLevel {
  /// Subtle — cards on top of backgrounds
  subtle,

  /// Standard — default ArenaCard, modals
  standard,

  /// Heavy — BottomSheet, full-screen overlays
  heavy,
}

class ArenaCard extends StatelessWidget {
  const ArenaCard({
    required this.child, super.key,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
    this.glowColor,
    this.height,
    this.width,
    this.onTap,
    this.margin,
    this.blur = 12.0,
    this.level = ArenaCardLevel.standard,
    this.borderRadius,
    this.enableEntryAnimation = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? glowColor;
  final double? height;
  final double? width;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final double blur;
  final ArenaCardLevel level;
  final double? borderRadius;
  final bool enableEntryAnimation;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ??
        switch (level) {
          ArenaCardLevel.subtle => 16.0,
          ArenaCardLevel.standard => 20.0,
          ArenaCardLevel.heavy => 24.0,
        };

    final bgOpacity = switch (level) {
      ArenaCardLevel.subtle => 0.55,
      ArenaCardLevel.standard => 0.72,
      ArenaCardLevel.heavy => 0.90,
    };

    final borderWidth = switch (level) {
      ArenaCardLevel.subtle => 1.0,
      ArenaCardLevel.standard => 1.0,
      ArenaCardLevel.heavy => 1.0,
    };

    final effectiveBorder = borderColor ?? Colors.white.withValues(alpha: 0.07);
    final effectiveGlow = glowColor;

    final Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppColors.surface2.withValues(alpha: bgOpacity),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: effectiveBorder,
              width: borderWidth,
            ),
            // Specular highlight — top edge catches "light"
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.04),
                Colors.transparent,
                Colors.transparent,
              ],
              stops: const [0.0, 0.3, 1.0],
            ),
          ),
          child: child,
        ),
      ),
    );

    Widget container = Container(
      margin: margin,
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          if (effectiveGlow != null)
            BoxShadow(
              color: effectiveGlow,
              blurRadius: 24,
              spreadRadius: -4,
            ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: card,
    );

    if (onTap != null) {
      container = GestureDetector(onTap: onTap, child: container);
    }

    if (enableEntryAnimation) {
      return container.animate().fadeIn(duration: 350.ms).slideY(
          begin: 0.04, end: 0, duration: 350.ms, curve: Curves.easeOutCubic,);
    }
    return container;
  }
}


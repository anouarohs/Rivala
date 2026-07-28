import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

/// D1.012 / D1.013 - Glass surface primitives.
///
/// Codifies the brand glassmorphism spec:
///   - cards     : sigma 12, alpha 0.55, radius 16
///   - sheets    : sigma 18, alpha 0.65, radius 24 (top), 0 (bottom)
///   - modals    : sigma 24, alpha 0.75, radius 28
///   - chips/HUD : sigma  8, alpha 0.70, radius 20 (full)
///
/// Rule (D1.012): never stack more than 2 [BackdropFilter]s. The
/// blur cost compounds; on iPhone 12 / Pixel 6 a third stacked
/// blur drops the frame budget below 16ms in scrolling lists. Use
/// the [RivalaGlass] primitive instead of inlining BackdropFilter
/// to make the violation visible at code review.
///
/// Each preset is a stateless wrapper around BackdropFilter +
/// translucent Container with a soft 0.5px hairline border. Pure
/// rendering only - never adds padding, semantics, or hit-testing
/// (compose with the caller's content widget).
class RivalaGlass {
  RivalaGlass._();

  /// In-feed card glass (default). 12px blur, surface2 at 55%, radius 16.
  static Widget card({
    required Widget child,
    double radius = 16,
    Color? tint,
    Color? borderColor,
  }) =>
      _Glass(
        sigma: 12,
        alpha: 0.55,
        radius: radius,
        tint: tint,
        borderColor: borderColor,
        child: child,
      );

  /// Bottom sheet glass. 18px blur, surface2 at 65%, top radius 24.
  static Widget sheet({
    required Widget child,
    double topRadius = 24,
    Color? tint,
  }) =>
      _Glass(
        sigma: 18,
        alpha: 0.65,
        radius: topRadius,
        topOnly: true,
        tint: tint,
        child: child,
      );

  /// Modal dialog glass. 24px blur, surface2 at 75%, radius 28.
  static Widget modal({
    required Widget child,
    double radius = 28,
    Color? tint,
  }) =>
      _Glass(
        sigma: 24,
        alpha: 0.75,
        radius: radius,
        tint: tint,
        child: child,
      );

  /// Chip / HUD glass. 8px blur, surface2 at 70%, full radius (capsule).
  static Widget chip({
    required Widget child,
    double radius = 20,
    Color? tint,
    Color? borderColor,
  }) =>
      _Glass(
        sigma: 8,
        alpha: 0.70,
        radius: radius,
        tint: tint,
        borderColor: borderColor,
        child: child,
      );
}

class _Glass extends StatelessWidget {
  const _Glass({
    required this.sigma,
    required this.alpha,
    required this.radius,
    required this.child,
    this.tint,
    this.borderColor,
    this.topOnly = false,
  });

  final double sigma;
  final double alpha;
  final double radius;
  final bool topOnly;
  final Color? tint;
  final Color? borderColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final br = topOnly
        ? BorderRadius.vertical(top: Radius.circular(radius))
        : BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: br,
      child: BackdropFilter(
        filter: V4Glass.surfaceFilter(sigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: (tint ?? AppColors.surface2).withValues(alpha: alpha),
            borderRadius: br,
            border: Border.all(
              color: borderColor ?? Colors.white.withValues(alpha: 0.06),
              width: 0.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

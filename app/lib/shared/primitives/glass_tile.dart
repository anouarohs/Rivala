// v18 D2.002 — Glass tile, the v13 signature surface.
//
// 5 levels (subtle / tile / heavy / accent / gold) reproducing the
// `LGTile` primitive from v13. Composed of:
//   1. ClipRRect (shape)
//   2. BackdropFilter blur (only when level=heavy/accent/gold to budget perf)
//   3. Semi-translucent base color
//   4. Specular overlay (135° highlight)
//   5. 1px translucent white border
//   6. Optional outer glow shadow (accent / gold only)
//
// Performance: max 4 GlassTile per screen on iPhone 12 (validated 60fps).
// On lower-end Android, fall back to flat surface2 via
// `MediaQuery.of(context).disableAnimations`.

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/primitives/specular.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

enum GlassLevel {
  /// Lowest blur, used for subtle inline pills and chips.
  subtle,

  /// Default tile glass (most cards).
  tile,

  /// Heavier blur for hero panels (max 1 per screen).
  heavy,

  /// Teal-tinted glass for primary CTAs and call-out blocks.
  accent,

  /// Gold-tinted glass for premium / TOTW / Elite division moments.
  gold,
}

class GlassTile extends StatelessWidget {
  const GlassTile({
    super.key,
    this.level = GlassLevel.tile,
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 12,
    this.onTap,
    this.semanticsLabel,
    required this.child,
  });

  final GlassLevel level;
  final EdgeInsets padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final Widget child;

  /// Blur sigma per level (matches v13 ratios).
  double get _blurSigma {
    switch (level) {
      case GlassLevel.subtle:
        return 0;
      case GlassLevel.tile:
        return 14;
      case GlassLevel.heavy:
        return 28;
      case GlassLevel.accent:
        return 20;
      case GlassLevel.gold:
        return 28;
    }
  }

  Color get _baseColor {
    switch (level) {
      case GlassLevel.subtle:
        return AppColors.surface2.withValues(alpha: 0.78);
      case GlassLevel.tile:
        return AppColors.surface2.withValues(alpha: 0.62);
      case GlassLevel.heavy:
        return AppColors.surface2.withValues(alpha: 0.48);
      case GlassLevel.accent:
        return AppColors.primary.withValues(alpha: 0.10);
      case GlassLevel.gold:
        return AppColors.goldBrand.withValues(alpha: 0.10);
    }
  }

  Color get _borderColor {
    switch (level) {
      case GlassLevel.accent:
        return AppColors.primary.withValues(alpha: 0.34);
      case GlassLevel.gold:
        return AppColors.goldBrand.withValues(alpha: 0.34);
      default:
        return AppColors.borderTranslucentHi;
    }
  }

  List<BoxShadow> get _shadows {
    switch (level) {
      case GlassLevel.subtle:
      case GlassLevel.tile:
        return const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ];
      case GlassLevel.heavy:
        return const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 36,
            offset: Offset(0, 12),
          ),
        ];
      case GlassLevel.accent:
        return [
          const BoxShadow(
            color: Color(0x55000000),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.10),
            blurRadius: 24,
          ),
        ];
      case GlassLevel.gold:
        return [
          const BoxShadow(
            color: Color(0x55000000),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.goldBrand.withValues(alpha: 0.12),
            blurRadius: 24,
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final disableEffects = MediaQuery.of(context).disableAnimations;
    final shape = BorderRadius.circular(borderRadius);

    Widget content = Container(
      decoration: BoxDecoration(
        color: _baseColor,
        borderRadius: shape,
        border: Border.all(color: _borderColor, width: 1),
        boxShadow: disableEffects ? null : _shadows,
      ),
      child: Stack(
        children: [
          if (!disableEffects) Specular(borderRadius: shape, opacity: 0.6),
          Padding(padding: padding, child: child),
        ],
      ),
    );

    if (_blurSigma > 0 && !disableEffects) {
      content = ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: V4Glass.surfaceFilter(_blurSigma),
          child: content,
        ),
      );
    } else {
      content = ClipRRect(borderRadius: shape, child: content);
    }

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: shape,
          child: content,
        ),
      );
    }

    if (semanticsLabel != null) {
      content = Semantics(label: semanticsLabel, child: content);
    }

    return RepaintBoundary(child: content);
  }
}

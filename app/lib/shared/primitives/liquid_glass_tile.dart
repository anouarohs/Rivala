import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/app_spacing.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

/// S112 — Liquid Glass tile (iOS 26 grammar + the beloved v11 match-center
/// stat tile). A frosted translucent card with a teal edge-light glowing
/// up from the bottom rim — the signature that made the v11 prototype read
/// premium. Reference: claude_design_v11/assets/match_center_v2.png.
///
/// Doctrine fit: glass belongs on floating/data surfaces over texture, not
/// on the flat canvas. Use for stat tiles, AI-analyst cards, sheets. The
/// blur is baked (never animated). One accent glow (teal by default; pass
/// a team/division colour for context).
class LiquidGlassTile extends StatelessWidget {
  const LiquidGlassTile({
    required this.child,
    super.key,
    this.glow,
    this.padding = const EdgeInsets.all(AppSpacing.x4),
    this.radius = AppRadius.lg,
    this.blur = 16,
  });

  final Widget child;

  /// Edge-light colour. Null → brand teal.
  final Color? glow;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final g = glow ?? AppColors.primary;
    final r = BorderRadius.circular(radius);
    final reduce = MediaQuery.of(context).disableAnimations;

    return ClipRRect(
      borderRadius: r,
      child: Stack(
        children: [
          // 1. Frosted glass — blur what's behind + a faint light fill.
          if (!reduce)
            Positioned.fill(
              child: BackdropFilter(
                filter: V4Glass.surfaceFilter(blur),
                child: const ColoredBox(color: Color(0x0AFFFFFF)),
              ),
            )
          else
            const Positioned.fill(
              child: ColoredBox(color: Color(0x14121F2C)),
            ),

          // 2. Vertical body wash — top a touch lighter (specular volume).
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.05),
                    Colors.white.withValues(alpha: 0.0),
                    g.withValues(alpha: 0.05),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),

          // 3. Bottom edge-light — the v11 signature glow rising from the rim.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: radius * 3.2,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      g.withValues(alpha: 0.22),
                      g.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 4. Bright rim line at the very bottom edge.
          Positioned(
            left: radius,
            right: radius,
            bottom: 0,
            height: 1.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: LinearGradient(
                  colors: [
                    g.withValues(alpha: 0.0),
                    g.withValues(alpha: 0.9),
                    g.withValues(alpha: 0.0),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: g.withValues(alpha: 0.5),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),

          // 5. Hairline border for the glass edge.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: r,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10),
                    width: 0.8,
                  ),
                ),
              ),
            ),
          ),

          // 6. Content.
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

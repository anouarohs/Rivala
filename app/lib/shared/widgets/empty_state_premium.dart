import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// P03 — Premium minimalist empty state.
///
/// Replaces generic Material icon empty states with SVG glyph + editorial
/// typography + dual CTA (primary teal + secondary ghost text).
/// Used across Explore, Missions, Profile recent form, Chat empty room,
/// Leaderboard empty week.
///
/// Design tokens: Anton 18pt headline, Inter 13pt subline at 70% opacity,
/// SVG glyph 96×96 tinted teal-muted via ColorFilter.srcIn.
class EmptyStatePremium extends StatelessWidget {
  const EmptyStatePremium({
    super.key,
    required this.svgAsset,
    required this.headline,
    required this.primaryCta,
    required this.onPrimary,
    this.subline,
    this.secondaryCta,
    this.onSecondary,
  });

  /// Path to SVG glyph (e.g. 'assets/badges/glyphs/target.svg').
  final String svgAsset;

  /// Anton 18pt display headline.
  final String headline;

  /// Optional Inter 13pt muted subline.
  final String? subline;

  /// Primary CTA label (teal filled button).
  final String primaryCta;

  /// Primary CTA callback.
  final VoidCallback onPrimary;

  /// Optional secondary CTA (ghost text button).
  final String? secondaryCta;

  /// Secondary CTA callback.
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                svgAsset,
                width: 72,
                height: 72,
                colorFilter: ColorFilter.mode(
                  AppColors.primary.withValues(alpha: 0.35),
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                headline,
                textAlign: TextAlign.center,
                style: BrandTypography.display(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.foreground,
                ),
              ),
              if (subline != null) ...[
                const SizedBox(height: 8),
                Text(
                  subline!,
                  textAlign: TextAlign.center,
                  style: BrandTypography.body(
                    fontSize: 13,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton(
                  onPressed: onPrimary,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    primaryCta,
                    style: BrandTypography.display(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.background,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              if (secondaryCta != null && onSecondary != null) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: onSecondary,
                  child: Text(
                    secondaryCta!,
                    style: BrandTypography.body(
                      fontSize: 13,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.04, end: 0);
  }
}

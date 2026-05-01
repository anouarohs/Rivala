import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// Rivala type scale.
///
/// The runtime bundle ships three families:
///   * SpaceGrotesk (500, 700) — display / hero / tile labels
///   * Inter        (400, 500, 600) — body, UI, descriptions
///   * JetBrainsMono (500, 600, 700) — KPIs, scores, timestamps
///
/// The constants below are the seven scales we use across the app. Add
/// here BEFORE inlining a new `TextStyle(fontFamily: ..., fontSize: ...)`
/// at a callsite. Drift across screens is what kills brand consistency.
///
/// Source-of-truth doc: `shared/brand/README.md` (typography table).
class BrandTypography {
  BrandTypography._();

  // ── Display (SpaceGrotesk Bold) ───────────────────────────────────────

  /// Hero title, splash wordmark. 32sp.
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontWeight: FontWeight.w700,
    fontSize: 32,
    height: 1.1,
    letterSpacing: -0.5,
    color: AppColors.foreground,
  );

  /// Section header, panel title. 22sp.
  static const TextStyle displayMedium = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontWeight: FontWeight.w700,
    fontSize: 22,
    height: 1.2,
    color: AppColors.foreground,
  );

  /// Card title. 16sp.
  static const TextStyle displaySmall = TextStyle(
    fontFamily: 'SpaceGrotesk',
    fontWeight: FontWeight.w700,
    fontSize: 16,
    height: 1.3,
    color: AppColors.foreground,
  );

  // ── Body (Inter) ──────────────────────────────────────────────────────

  /// Default body copy. 14sp.
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 1.4,
    color: AppColors.foreground,
  );

  /// Caption, footnote, secondary metadata. 12sp.
  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 1.35,
    color: AppColors.mutedForeground,
  );

  // ── Numeric / mono (JetBrainsMono) ────────────────────────────────────

  /// Hero numeric — coin balance, division progress, big KPI. 24sp.
  static const TextStyle monoLarge = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontWeight: FontWeight.w700,
    fontSize: 24,
    letterSpacing: 0.5,
    color: AppColors.foreground,
  );

  /// Stat box value, leaderboard rank. 14sp.
  static const TextStyle monoMedium = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontWeight: FontWeight.w600,
    fontSize: 14,
    letterSpacing: 0.5,
    color: AppColors.foreground,
  );

  /// Tag, badge label, timestamp. 10sp.
  static const TextStyle monoSmall = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontWeight: FontWeight.w600,
    fontSize: 10,
    letterSpacing: 1,
    color: AppColors.mutedForeground,
  );
}

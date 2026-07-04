import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/count_up.dart';

/// v18.2.11 P1.7 — Premium data-first stat card.
///
/// Inspired by data-viz best practices (big number first, label
/// secondary, trend tertiary). Replaces the thin "stat tile" pattern
/// scattered across the app with a single hero card design.
///
/// Layout (top → bottom):
///   1. Top row : optional crest (left) + label (right, mono small)
///   2. Center  : BIG NUMBER via CountUp (Anton display 40-56pt)
///   3. Bottom  : optional trend chip OR caption
///
/// Use cases (cf. strategy doc §2):
///   - MyClubCard 3-stat row (24H / 7J / COINS)
///   - Match Log header (lifetime tribunes)
///   - Profile UHD header (coins / xp / rank)
///   - TipsterCard (win rate / picks / followers)
///
/// API choices:
///   - `value` is int (CountUp ticks integers). For percentages, pass
///     the int (e.g. 87 for 87%) and use [valueSuffix] = '%'.
///   - [formatter] overrides default formatting (e.g. compact 1.2k).
///   - [trend] is a plain string ("+12 cette semaine") — caller decides
///     localization. Renders as a small accent chip below the number.
class StatMuseStatCard extends StatelessWidget {
  const StatMuseStatCard({
    required this.value,
    required this.label,
    super.key,
    this.accentColor = AppColors.primary,
    this.crestAsset,
    this.trend,
    this.valuePrefix = '',
    this.valueSuffix = '',
    this.formatter,
    this.bigSize = 44,
    this.compact = false,
  });

  /// The big number. Animates from 0 (or previous value) on build.
  final int value;

  /// Mono small-caps label (e.g. "TRIBUNES", "WIN RATE", "BLOCKS 24H").
  final String label;

  /// Brand accent color for the big number + trend chip.
  final Color accentColor;

  /// Optional crest SVG asset path. When provided, renders a 32×32
  /// crest top-left (use ClubCrestPremium externally for premium frame).
  final String? crestAsset;

  /// Optional trend caption shown below the big number (e.g. "+12 / 7d").
  /// Renders as a chip with [accentColor] background tinted 14%.
  final String? trend;

  /// Prefix shown immediately before the formatted value (e.g. '+', '-').
  final String valuePrefix;

  /// Suffix shown immediately after the formatted value (e.g. '%', 'pts').
  final String valueSuffix;

  /// Optional custom formatter. Default: `'$v'` for v < 1000, then
  /// k/M compact when [compact] is true.
  final String Function(int)? formatter;

  /// Big number font size. Default 44. Use 32-36 for grid cells,
  /// 48-56 for hero placements.
  final double bigSize;

  /// Use compact k/M formatting (84523 → "85k") for large numbers.
  /// Default false (raw integer rendering with thin space grouping).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.surface2.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top row: crest + label
          Row(
            children: [
              if (crestAsset != null) ...[
                ClipOval(
                  child: SvgPicture.asset(
                    crestAsset!,
                    width: 22,
                    height: 22,
                    placeholderBuilder: (_) => const SizedBox(
                      width: 22,
                      height: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  label,
                  style: BrandTypography.mono(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: AppColors.mutedForeground,
                    letterSpacing: 1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Center: BIG NUMBER
          CountUp(
            value: value,
            formatter: (v) {
              final formatted = formatter != null
                  ? formatter!(v)
                  : compact
                      ? _compactFormat(v)
                      : '$v';
              return '$valuePrefix$formatted$valueSuffix';
            },
            // S100 Scoreboard Numerals — stat KPIs are Archivo speed
            // (condensed-heavy italic, tabular figures baked in).
            style: BrandTypography.speed(
              fontSize: bigSize,
              color: accentColor,
            ),
          ),
          if (trend != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                trend!,
                style: BrandTypography.mono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                  letterSpacing: 0.6,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Compact formatting: 84523 → "85k", 1023456 → "1M".
  static String _compactFormat(int v) {
    if (v < 1000) return '$v';
    if (v < 1000000) return '${(v / 1000).toStringAsFixed(1)}k';
    if (v < 1000000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    return '${(v / 1000000000).toStringAsFixed(1)}B';
  }
}

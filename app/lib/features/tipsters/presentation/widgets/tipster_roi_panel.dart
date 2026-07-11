import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_roi_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/count_up.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// v18.1.8 — Tipster ROI panel.
///
/// Three sparkline-style line charts in a single ArenaCard:
///   • Win-rate (%)
///   • ROI (%)  — green/red split based on sign
///   • Followers (Δ)
///
/// All three pull from the same [tipsterRoiWindowProvider] so a single
/// fetch covers the whole panel. Empty-state shows a "no data yet" callout
/// (new tipsters won't have snapshots until the daily cron has run once).
class TipsterRoiPanel extends ConsumerWidget {
  const TipsterRoiPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final windowAsync = ref.watch(tipsterRoiWindowProvider);

    return windowAsync.when(
      loading: () => const ShimmerCard(height: 280),
      error: (_, __) => const SizedBox.shrink(),
      data: (window) {
        if (window.isEmpty) {
          return ArenaCard(
            level: ArenaCardLevel.subtle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(),
                const SizedBox(height: 16),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Pas encore de snapshot — le cron quotidien capture ton ROI à minuit.',
                      textAlign: TextAlign.center,
                      style: BrandTypography.body(
                        fontSize: 12,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return ArenaCard(
          level: ArenaCardLevel.subtle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(),
              const SizedBox(height: 18),

              // ── KPI row ────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _Kpi(
                      label: 'WIN RATE',
                      value: window.latestWinRate,
                      suffix: '%',
                      color: AppColors.primary,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 38,
                    color: AppColors.border.withValues(alpha: 0.4),
                  ),
                  Expanded(
                    child: _Kpi(
                      label: 'ROI',
                      value: window.latestRoi,
                      suffix: '%',
                      color: window.latestRoi >= 0
                          ? AppColors.profit
                          : AppColors.loss,
                      showSign: true,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 38,
                    color: AppColors.border.withValues(alpha: 0.4),
                  ),
                  Expanded(
                    child: _Kpi(
                      label: 'FOLLOWERS Δ',
                      value: window.followerDelta.toDouble(),
                      suffix: '',
                      color: window.followerDelta >= 0
                          ? AppColors.profit
                          : AppColors.loss,
                      showSign: true,
                      decimals: 0,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // ── Chart ──────────────────────────────────────────────
              SizedBox(
                height: 140,
                child: _RoiTripleChart(window: window),
              ),

              const SizedBox(height: 10),
              // Non-const: the followers label resolves via .tr().
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _LegendDot(color: AppColors.primary, label: 'Win rate'),
                  const SizedBox(width: 14),
                  const _LegendDot(color: AppColors.warning, label: 'ROI'),
                  const SizedBox(width: 14),
                  _LegendDot(
                    color: AppColors.mutedForeground,
                    label: 'tipsters.followers_label'.tr(),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'ROI — 30 DERNIERS JOURS',
          style: BrandTypography.mono(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
            letterSpacing: 1.2,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'LIVE',
            style: BrandTypography.mono(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.label,
    required this.value,
    required this.suffix,
    required this.color,
    this.showSign = false,
    this.decimals = 1,
  });

  final String label;
  final double value;
  final String suffix;
  final Color color;
  final bool showSign;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: BrandTypography.mono(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.mutedForeground,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 4),
        CountUp(
          value: value.round(),
          formatter: (v) {
            final sign = showSign && v > 0 ? '+' : '';
            // CountUp ticks integers, but we still want to show the
            // raw fractional latest value below the tween end for
            // accuracy on ROI. So we format the *target* value with
            // decimals from the underlying [value] (passed via closure).
            final shown = (v == value.round())
                ? value.toStringAsFixed(decimals)
                : v.toStringAsFixed(0);
            return '$sign$shown$suffix';
          },
          style: BrandTypography.display(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: BrandTypography.mono(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.mutedForeground,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _RoiTripleChart extends StatelessWidget {
  const _RoiTripleChart({required this.window});
  final TipsterRoiWindow window;

  @override
  Widget build(BuildContext context) {
    // X-axis: day index 0..(n-1) along the snapshot series.
    // We render 3 normalised series on a 0..1 Y-axis so they share one
    // chart frame without one variable's units dominating the scale.
    final winrateSpots = _normalised(
      window.series.map((s) => s.winRate).toList(),
      lo: 0,
      hi: 100,
    );
    final roiSpots = _normalisedSigned(
      window.series.map((s) => s.roi).toList(),
    );
    final followerSpots = _normalisedAuto(
      window.series.map((s) => s.followersCount.toDouble()).toList(),
    );

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (window.series.length - 1).toDouble().clamp(1, double.infinity),
        minY: 0,
        maxY: 1,
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          _line(winrateSpots, AppColors.primary, fill: true),
          _line(roiSpots, AppColors.warning),
          _line(followerSpots, AppColors.mutedForeground, dashed: true),
        ],
      ),
    );
  }

  LineChartBarData _line(
    List<FlSpot> spots,
    Color color, {
    bool fill = false,
    bool dashed = false,
  }) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 2.4,
      isStrokeCapRound: true,
      dashArray: dashed ? const [4, 4] : null,
      dotData: const FlDotData(show: false),
      belowBarData: fill
          ? BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: 0.18),
                  color.withValues(alpha: 0),
                ],
              ),
            )
          : BarAreaData(),
    );
  }

  // Map [lo, hi] -> [0, 1] for win-rate (always positive, capped).
  List<FlSpot> _normalised(List<double> ys, {required double lo, required double hi}) {
    final span = (hi - lo).abs();
    return List.generate(ys.length, (i) {
      final y = ((ys[i] - lo) / (span == 0 ? 1 : span)).clamp(0.0, 1.0);
      return FlSpot(i.toDouble(), y);
    });
  }

  // ROI can be negative. Centre 0 -> 0.5, scale to [-100, +100] -> [0, 1].
  List<FlSpot> _normalisedSigned(List<double> ys) {
    return List.generate(ys.length, (i) {
      final y = (0.5 + (ys[i] / 200)).clamp(0.0, 1.0);
      return FlSpot(i.toDouble(), y);
    });
  }

  // Followers: auto-scale to the series min/max so we always see the
  // shape of the curve regardless of absolute count.
  List<FlSpot> _normalisedAuto(List<double> ys) {
    if (ys.isEmpty) return const [];
    final lo = ys.reduce((a, b) => a < b ? a : b);
    final hi = ys.reduce((a, b) => a > b ? a : b);
    final span = (hi - lo).abs();
    return List.generate(ys.length, (i) {
      final y = span == 0 ? 0.5 : ((ys[i] - lo) / span).clamp(0.0, 1.0);
      return FlSpot(i.toDouble(), y);
    });
  }
}

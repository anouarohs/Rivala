import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/live/data/match_stats_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class ArenaStatsViz extends StatelessWidget {
  const ArenaStatsViz({required this.stats, super.key});
  final MatchStats stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!stats.hasData)
          // Stats are still mocked because the live row hasn't landed.
          // Surface a small hint so users understand why numbers are
          // approximate; full data takes over the moment sync-live-
          // scores fires.
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface3.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'match.stats.empty_hint'.tr(),
                style: BrandTypography.mono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedForeground,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ),

        // 1. Possession Hub
        _buildPossessionSection(),
        const SizedBox(height: 32),

        // 2. xG row — only shown when API-Football has returned values.
        // We never fabricate xG because the metric is too easy to
        // misrepresent in a launch demo (LAW-26 server-as-truth +
        // anti-gambling-promise stance).
        if (stats.hasXgData) ...[
          _XgRow(homeXg: stats.homeXg, awayXg: stats.awayXg),
          const SizedBox(height: 24),
        ],

        // 3. Technical Stats Bars
        _ComparisonBar(
          label: 'match.stats.shots'.tr(),
          homeValue: stats.homeShots,
          awayValue: stats.awayShots,
        ),
        _ComparisonBar(
          label: 'match.stats.shots_on_target'.tr(),
          homeValue: stats.homeShotsOnTarget,
          awayValue: stats.awayShotsOnTarget,
        ),
        _ComparisonBar(
          label: 'match.stats.attacks'.tr(),
          homeValue: stats.homeAttacks,
          awayValue: stats.awayAttacks,
        ),
        _ComparisonBar(
          label: 'match.stats.dangerous_attacks'.tr(),
          homeValue: stats.homeDangerousAttacks,
          awayValue: stats.awayDangerousAttacks,
        ),
      ],
    );
  }

  Widget _buildPossessionSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _PossessionSide(
            label: 'match.side_home'.tr(),
            value: stats.homePossession,
            color: AppColors.primary),
        RepaintBoundary(
          child: SizedBox(
            width: 120,
            height: 120,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    color: AppColors.primary,
                    value: stats.homePossession.toDouble(),
                    radius: 12,
                    showTitle: false,
                    badgeWidget: _buildBadge('${stats.homePossession}%'),
                  ),
                  PieChartSectionData(
                    color: Colors.white.withValues(alpha: 0.05),
                    value: stats.awayPossession.toDouble(),
                    radius: 10,
                    showTitle: false,
                  ),
                ],
              ),
            ),
          ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
        ),
        _PossessionSide(
            label: 'match.side_away'.tr(),
            value: stats.awayPossession,
            color: AppColors.mutedForeground),
      ],
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
      ),
      // S100 Scoreboard Numerals — possession % badge.
      child: Text(text,
          style: BrandTypography.speed(
              color: AppColors.primary, fontSize: 10)),
    );
  }
}

class _XgRow extends StatelessWidget {
  const _XgRow({required this.homeXg, required this.awayXg});

  final double homeXg;
  final double awayXg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.10),
            AppColors.surface3,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.32)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  homeXg.toStringAsFixed(2),
                  // S100 Scoreboard Numerals — xG value.
                  style: BrandTypography.speed(
                    fontSize: 22,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'match.stats.xg_home'.tr(),
                  style: BrandTypography.mono(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
            ),
            child: Text(
              'xG',
              style: BrandTypography.mono(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  awayXg.toStringAsFixed(2),
                  // S100 Scoreboard Numerals — xG value.
                  style: BrandTypography.speed(
                    fontSize: 22,
                    color: AppColors.accent,
                  ),
                ),
                Text(
                  'match.stats.xg_away'.tr(),
                  style: BrandTypography.mono(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mutedForeground,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 320.ms);
  }
}

class _PossessionSide extends StatelessWidget {
  const _PossessionSide(
      {required this.label, required this.value, required this.color});
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // S100 Scoreboard Numerals — possession KPI.
        Text('$value%',
            style: BrandTypography.speed(
              fontSize: 24,
              color: color,
            )),
        Text(label,
            style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 1)),
      ],
    );
  }
}

class _ComparisonBar extends StatelessWidget {
  const _ComparisonBar(
      {required this.label, required this.homeValue, required this.awayValue});
  final String label;
  final int homeValue;
  final int awayValue;

  @override
  Widget build(BuildContext context) {
    final total = homeValue + awayValue;
    final homePercent = total == 0 ? 0.5 : homeValue / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$homeValue',
                // S100 Scoreboard Numerals — stat value.
                style: BrandTypography.speed(
                  fontSize: 13,
                  color: AppColors.primary,
                ),
              ),
              Text(label.toUpperCase(),
                  style: BrandTypography.display(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.mutedForeground,
                    letterSpacing: 1,
                  )),
              Text(
                '$awayValue',
                // S100 Scoreboard Numerals — stat value.
                style: BrandTypography.speed(
                  fontSize: 13,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Stack(
            children: [
              Container(
                height: 6,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Row(
                    children: [
                      Container(
                        height: 6,
                        width: constraints.maxWidth * homePercent,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [AppColors.primary, AppColors.accent]),
                          borderRadius: BorderRadius.horizontal(
                              left: const Radius.circular(3),
                              right:
                                  Radius.circular(homePercent >= 0.95 ? 3 : 0)),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ).animate().scaleX(
                          begin: 0,
                          duration: 800.ms,
                          curve: Curves.easeOutCubic),
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

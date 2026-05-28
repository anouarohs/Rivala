import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/mining_ledger_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/count_up.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// v18.2.0 — Match Log screen (renamed from "Mining Ledger" for foot-social
/// wording).
///
/// Reads `myMiningStatsProvider` for the aggregate header (tribunes,
/// performances, lifetime mined) and `myMiningBlocksProvider` for the
/// scrolling list of recent performances. Each row uses foot-themed copy
/// (ENTRAÎNEMENT / COMPÉTITION / RECRUE / etc.) instead of the raw
/// action_type from the chain.
///
/// First visible UI consuming the v18.2.0 mining_ledger_repository.dart.
/// Route: `/profile/match-log`.
class MatchLogScreen extends ConsumerWidget {
  const MatchLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(myMiningStatsProvider);
    final blocksAsync = ref.watch(myMiningBlocksProvider(50));

    return ArenaScaffold(
      showBackButton: true,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface2,
          onRefresh: () async {
            ref
              ..invalidate(myMiningStatsProvider)
              ..invalidate(myMiningBlocksProvider(50));
            await Future<void>.delayed(const Duration(milliseconds: 300));
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: _MatchLogHeader(statsAsync: statsAsync),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Text(
                    'profile.match_log.title'.tr(),
                    style: BrandTypography.mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ),
              blocksAsync.when(
                loading: () => SliverList(
                  delegate: SliverChildListDelegate(
                    List.generate(
                      6,
                      (i) => const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ShimmerCard(height: 64),
                      ),
                    ),
                  ),
                ),
                error: (_, __) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorState(),
                ),
                data: (blocks) {
                  if (blocks.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final block = blocks[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: _BlockRow(block: block, index: index),
                        );
                      },
                      childCount: blocks.length,
                    ),
                  );
                },
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchLogHeader extends StatelessWidget {
  const _MatchLogHeader({required this.statsAsync});

  final AsyncValue<MiningStats> statsAsync;

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      level: ArenaCardLevel.heavy,
      glowColor: AppColors.primary.withValues(alpha: 0.10),
      child: statsAsync.when(
        loading: () => const SizedBox(
          height: 110,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
        error: (_, __) => const _StatsRow(stats: MiningStats.empty),
        data: (stats) => _StatsRow(stats: stats),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});
  final MiningStats stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'profile.match_log.season_header'.tr(),
          style: BrandTypography.mono(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            color: AppColors.mutedForeground,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'profile.match_log.stat_tribunes'.tr(),
                value: stats.totalBlocksMined,
                accent: AppColors.primary,
              ),
            ),
            Container(
              width: 1,
              height: 44,
              color: AppColors.border.withValues(alpha: 0.4),
            ),
            Expanded(
              child: _StatTile(
                label: 'profile.match_log.stat_today'.tr(),
                value: stats.blocksLast24h,
                accent: AppColors.warning,
              ),
            ),
            Container(
              width: 1,
              height: 44,
              color: AppColors.border.withValues(alpha: 0.4),
            ),
            Expanded(
              child: _StatTile(
                label: 'profile.match_log.stat_coins_lifetime'.tr(),
                value: stats.totalCoinsMined,
                accent: AppColors.profit,
                compact: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.accent,
    this.compact = false,
  });

  final String label;
  final int value;
  final Color accent;
  final bool compact;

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
          value: value,
          formatter: (v) {
            if (!compact || v < 1000) return '$v';
            if (v < 1000000) return '${(v / 1000).toStringAsFixed(1)}k';
            return '${(v / 1000000).toStringAsFixed(1)}M';
          },
          style: BrandTypography.display(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: accent,
          ),
        ),
      ],
    );
  }
}

class _BlockRow extends StatelessWidget {
  const _BlockRow({required this.block, required this.index});

  final MiningBlock block;
  final int index;

  @override
  Widget build(BuildContext context) {
    final timeStr = _formatTime(block.minedAt);
    final actionFr = _actionToFrench(block.actionType);

    return ArenaCard(
      level: ArenaCardLevel.subtle,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      // Disable per-row entry animation (we drive a cascading one below).
      enableEntryAnimation: false,
      child: Row(
        children: [
          // Icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _iconBg(block.actionType).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _icon(block.actionType),
              size: 18,
              color: _iconBg(block.actionType),
            ),
          ),
          const SizedBox(width: 12),
          // Label + meta
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionFr,
                  style: BrandTypography.display(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      timeStr,
                      style: BrandTypography.mono(
                        fontSize: 10,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                    if (block.multiplier > 1) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'x${block.multiplier.toStringAsFixed(1)}',
                          style: BrandTypography.mono(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: AppColors.warning,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Text(
                      '[#${block.shortHash}]',
                      style: BrandTypography.mono(
                        fontSize: 9,
                        color: AppColors.mutedForeground
                            .withValues(alpha: 0.7),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Reward
          Text(
            '+${block.rewardCoins}',
            style: BrandTypography.mono(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppColors.profit,
            ),
          ),
        ],
      ),
    )
        .animate(delay: (index * 40).ms)
        .fadeIn(duration: 220.ms)
        .slideY(
          begin: 0.18,
          end: 0,
          duration: 280.ms,
          curve: Curves.easeOutCubic,
        );
  }

  static String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final isToday = dt.year == now.year &&
        dt.month == now.month &&
        dt.day == now.day;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    if (isToday) return '$hh:$mm';
    final yest = now.subtract(const Duration(days: 1));
    final isYest =
        dt.year == yest.year && dt.month == yest.month && dt.day == yest.day;
    if (isYest) {
      return 'profile.match_log.time_yesterday'
          .tr(namedArgs: {'time': '$hh:$mm'});
    }
    final dd = dt.day.toString().padLeft(2, '0');
    final mo = dt.month.toString().padLeft(2, '0');
    return '$dd/$mo $hh:$mm';
  }

  static String _actionToFrench(String code) {
    final key = switch (code) {
      'power_claim' => 'power_claim',
      'wheel_spin' || 'wheel_spin_paid' => 'wheel_spin',
      'scratch_reveal' => 'scratch_reveal',
      'shootout_goal' => 'shootout_goal',
      'pick_win' => 'pick_win',
      'quiz_completed' => 'quiz_completed',
      'daily_login' => 'daily_login',
      'welcome_bonus' => 'welcome_bonus',
      'first_win_bonus' => 'first_win_bonus',
      'referral_referrer' || 'referral_referred' => 'referral',
      'ad_watched' => 'ad_watched',
      'bp_tier_claim' => 'bp_tier_claim',
      'network_boost' => 'network_boost', // v18.2.11 P0.11
      _ => 'unknown',
    };
    return 'profile.match_log.actions.$key'.tr();
  }

  static IconData _icon(String code) => switch (code) {
        'power_claim' => Icons.bolt,
        'wheel_spin' || 'wheel_spin_paid' => Icons.casino,
        'scratch_reveal' => Icons.diamond_outlined,
        'shootout_goal' => Icons.sports_soccer,
        'pick_win' => Icons.emoji_events,
        'quiz_completed' => Icons.quiz,
        'daily_login' => Icons.calendar_today,
        'welcome_bonus' => Icons.celebration,
        'first_win_bonus' => Icons.stars,
        'referral_referrer' || 'referral_referred' => Icons.people_alt,
        'ad_watched' => Icons.play_circle,
        'bp_tier_claim' => Icons.military_tech,
        'network_boost' => Icons.rocket_launch, // v18.2.11 P0.11
        _ => Icons.bolt,
      };

  static Color _iconBg(String code) => switch (code) {
        'pick_win' => AppColors.profit,
        'shootout_goal' => AppColors.warning,
        'referral_referrer' || 'referral_referred' => AppColors.accent,
        'ad_watched' => AppColors.warning,
        'wheel_spin' || 'wheel_spin_paid' => AppColors.warning,
        'scratch_reveal' => AppColors.accent,
        'network_boost' => AppColors.accent, // v18.2.11 P0.11
        _ => AppColors.primary,
      };
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.stadium_outlined,
              size: 56,
              color: AppColors.mutedForeground,
            ),
            const SizedBox(height: 16),
            Text(
              'profile.match_log.empty_title'.tr(),
              style: BrandTypography.display(
                fontWeight: FontWeight.w900,
                color: AppColors.foreground,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'profile.match_log.empty_body'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off,
              size: 48,
              color: AppColors.mutedForeground,
            ),
            const SizedBox(height: 12),
            Text(
              'common.error_generic'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

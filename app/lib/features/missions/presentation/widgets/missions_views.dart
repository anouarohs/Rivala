import 'dart:async';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:rivala/core/providers/premium_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/ads_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/missions/data/missions_repository.dart';
import 'package:rivala/features/missions/presentation/widgets/daily_tasks_ring.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_streak_banner.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';
import 'package:rivala/shared/widgets/empty_state_premium.dart';

/// Missions screen visual module — extracted from missions_screen.dart in
/// v18.0.23 (pure cut, no behavioural change).
///
/// Public surface (consumed by MissionsScreen TabBarView):
///   - [MissionsListUhd]  daily/weekly missions tab
///   - [QuizzesListUhd]   quizzes tab
///
/// Internal helpers (WorldCupPromoBanner, MissionCardUhd+State,
/// UhdProgressBar, UhdRewardChip, QuizCardUhd, QuizHeroUhd) stay
/// file-private.

class MissionsListUhd extends ConsumerWidget {
  const MissionsListUhd({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMissions = ref.watch(missionsWithProgressProvider);

    return asyncMissions.when(
      data: (missions) {
        if (missions.isEmpty) {
          return EmptyStatePremium(
            svgAsset: 'assets/badges/glyphs/target.svg',
            headline: 'missions.empty_title'.tr(),
            subline: 'missions.empty_subtitle'.tr(),
            primaryCta: 'missions.empty_cta'.tr(),
            onPrimary: () => context.go('/'),
          );
        }

        final wcFlagAsync = ref.watch(featureFlagProvider('wc2026_mode'));
        final isWcMode = wcFlagAsync.valueOrNull == 'true';

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(missionsWithProgressProvider),
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              const SliverPadding(padding: EdgeInsets.only(top: 130)),
              const SliverToBoxAdapter(child: DailyTasksRing()),
              SliverToBoxAdapter(
                child: const ArenaStreakBanner()
                    .animate()
                    .fadeIn(duration: 600.ms),
              ),
              if (isWcMode) ...[
                const SliverPadding(padding: EdgeInsets.only(top: 24)),
                const SliverToBoxAdapter(child: _WorldCupPromoBanner()),
              ],
              const SliverPadding(padding: EdgeInsets.only(top: 24)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final mission = missions[index];
                      return _MissionCardUhd(mission: mission)
                          .animate()
                          .fadeIn(delay: (index * 50).ms, duration: 400.ms)
                          .slideX(
                            begin: 0.05,
                            end: 0,
                            curve: Curves.easeOutCubic,
                          );
                    },
                    childCount: missions.length,
                  ),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 150)),
            ],
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (err, _) => Center(
        child: Text(
          'Error: $err',
          style: const TextStyle(color: AppColors.foreground),
        ),
      ),
    );
  }
}

class _WorldCupPromoBanner extends StatelessWidget {
  const _WorldCupPromoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.missionRedDark, AppColors.missionRedLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.missionRedDark.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -20,
            top: -20,
            child: Opacity(
              opacity: 0.2,
              child: Icon(Icons.public, size: 160, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 24,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'QUEST TO 2026'.toUpperCase(),
                      style: BrandTypography.display(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Exclusive WC missions are active. Earn special badges and double coins on qualification matches.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate(onPlay: (controller) => controller.repeat()).shimmer(
          duration: 4.seconds,
          color: Colors.white10,
        );
  }
}

class _MissionCardUhd extends ConsumerStatefulWidget {
  const _MissionCardUhd({required this.mission});

  final Map<String, dynamic> mission;

  @override
  ConsumerState<_MissionCardUhd> createState() => _MissionCardUhdState();
}

class _MissionCardUhdState extends ConsumerState<_MissionCardUhd> {
  bool _isClaiming = false;

  Map<String, dynamic> get mission => widget.mission;

  @override
  Widget build(BuildContext context) {
    final isCompleted = mission['is_completed'] as bool;
    final isClaimed = mission['coins_claimed'] as bool;
    final progress = mission['progress'] as int;
    final target = mission['target'] as int;
    final pct = target == 0 ? 0.0 : (progress / target).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ArenaCard(
        level: ArenaCardLevel.subtle,
        padding: const EdgeInsets.all(24),
        borderColor: isCompleted && !isClaimed
            ? AppColors.primary
            : AppColors.surfaceHover,
        glowColor: isCompleted && !isClaimed
            ? AppColors.primary.withValues(alpha: 0.15)
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        (isCompleted ? AppColors.primary : AppColors.surface3)
                            .withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: (isCompleted
                              ? AppColors.primary
                              : AppColors.surfaceHover)
                          .withValues(alpha: 0.5),
                    ),
                  ),
                  child: Icon(
                    isCompleted
                        ? Icons.workspace_premium
                        : Icons.stars_outlined,
                    color: isCompleted
                        ? AppColors.primary
                        : AppColors.mutedForeground,
                    size: 24,
                  ),
                )
                    .animate(
                      onPlay: (controller) => isCompleted && !isClaimed
                          ? controller.repeat()
                          : null,
                    )
                    .shimmer(
                      duration: 2.seconds,
                    ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.getLocalizedName(mission, 'name').toUpperCase(),
                        style: BrandTypography.display(
                          color: AppColors.foreground,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.getLocalizedName(mission, 'description'),
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isCompleted && !isClaimed)
                  ElevatedButton(
                    onPressed: _isClaiming ? null : () => _claim(context, ref),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      elevation: 0,
                    ),
                    child: Text(
                      'missions.claim_cta'.tr(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                  )
                      .animate(onPlay: (controller) => controller.repeat())
                      .shimmer(
                        duration: 2.seconds,
                      ),
                // v18.3.30 B11 quest×2 — after claiming, offer "▶ ad → ×2"
                // once (server-capped by ad_quest_double_cap + the
                // reward_doubled guard). Hidden for ad-free/Premium users.
                if (isClaimed &&
                    !(mission['reward_doubled'] as bool? ?? false) &&
                    ((mission['reward_coins'] as int?) ?? 0) > 0 &&
                    !ref.watch(isAdFreeProvider))
                  ElevatedButton(
                    onPressed:
                        _isClaiming ? null : () => _doubleWithAd(context, ref),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      elevation: 0,
                    ),
                    child: Text(
                      'ads.watch_to_double_quest'.tr(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            _UhdProgressBar(
              pct: pct,
              label: '$progress / $target',
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _UhdRewardChip(
                  icon: Icons.toll,
                  value: mission['reward_coins'],
                  color: Colors.amber,
                ),
                const SizedBox(width: 12),
                _UhdRewardChip(
                  icon: Icons.bolt,
                  value: mission['reward_xp'],
                  color: AppColors.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _claim(BuildContext context, WidgetRef ref) async {
    if (_isClaiming) return;
    setState(() => _isClaiming = true);
    try {
      final rewardAmount = mission['reward_coins'] as int? ?? 0;
      await ref.read(missionsRepositoryProvider).claimReward(
            mission['id'] as String,
            mission['period_key'] as String,
          );

      if (context.mounted && rewardAmount > 0) {
        FloatingRewardOverlay.show(
          context,
          amount: rewardAmount,
          type: RewardType.coins,
        );
      }

      ref.invalidate(missionsWithProgressProvider);
    } on Exception catch (e) {
      if (context.mounted) {
        RivalaSnackbar.error(context, 'Error: $e');
      }
    } finally {
      if (mounted) setState(() => _isClaiming = false);
    }
  }

  /// v18.3.30 B11 quest×2 — watch a rewarded ad, then double this claimed
  /// mission reward via double_mission_reward_with_ad (server-capped by
  /// ad_quest_double_cap; reward_doubled guard prevents re-doubling).
  Future<void> _doubleWithAd(BuildContext context, WidgetRef ref) async {
    if (_isClaiming) return;
    setState(() => _isClaiming = true);
    try {
      final ad = await ref.read(adsServiceProvider).loadRewarded();
      if (!context.mounted) return;
      if (ad == null) {
        RivalaSnackbar.warning(context, 'ads.load_failed'.tr());
        return;
      }

      final completer = Completer<void>();
      ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          if (!completer.isCompleted) completer.complete();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          if (!completer.isCompleted) completer.complete();
        },
      );

      var earned = false;
      unawaited(ad.show(onUserEarnedReward: (_, __) => earned = true));
      await completer.future;
      if (!context.mounted || !earned) return;

      final result = await ref.read(missionsRepositoryProvider).doubleRewardWithAd(
            mission['id'] as String,
            mission['period_key'] as String,
          );
      if (!context.mounted) return;

      if (result['success'] == true) {
        FloatingRewardOverlay.show(
          context,
          amount: (result['amount'] as num?)?.toInt() ?? 0,
          type: RewardType.coins,
        );
        ref.invalidate(missionsWithProgressProvider);
      } else {
        RivalaSnackbar.info(context, 'ads.no_reward'.tr());
      }
    } on Exception catch (_) {
      if (context.mounted) {
        RivalaSnackbar.error(context, 'ads.credit_failed'.tr());
      }
    } finally {
      if (mounted) setState(() => _isClaiming = false);
    }
  }
}

class _UhdProgressBar extends StatelessWidget {
  const _UhdProgressBar({
    required this.pct,
    required this.label,
  });

  final double pct;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox.shrink(),
            Text(
              label,
              // S100 Scoreboard Numerals — progress counter.
              style: BrandTypography.speed(
                color: AppColors.primary,
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface3,
            borderRadius: BorderRadius.circular(10),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: pct),
            duration: 800.ms,
            curve: Curves.easeOutCubic,
            builder: (context, animatedPct, child) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: animatedPct,
                child: child,
              );
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [AppColors.missionBlueDeep, AppColors.primary],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UhdRewardChip extends StatelessWidget {
  const _UhdRewardChip({
    required this.icon,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final dynamic value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (value == null || value == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(
            '+$value',
            // S100 Scoreboard Numerals — reward amount.
            style: BrandTypography.speed(
              color: color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class QuizzesListUhd extends ConsumerWidget {
  const QuizzesListUhd({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncQuizzes = ref.watch(activeQuizzesProvider);

    return asyncQuizzes.when(
      data: (quizzes) {
        if (quizzes.isEmpty) {
          return Center(
            child: Text(
              'quizzes.empty'.tr(),
              style: const TextStyle(color: AppColors.mutedForeground),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(activeQuizzesProvider),
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              const SliverPadding(padding: EdgeInsets.only(top: 110)),
              const SliverToBoxAdapter(child: _QuizHeroUhd()),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.9,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final quiz = quizzes[index];
                      return _QuizCardUhd(quiz: quiz);
                    },
                    childCount: quizzes.length,
                  ),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 150)),
            ],
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (err, _) => Center(
        child: Text(
          'Error: $err',
          style: const TextStyle(color: AppColors.foreground),
        ),
      ),
    );
  }
}

class _QuizCardUhd extends StatelessWidget {
  const _QuizCardUhd({required this.quiz});

  final Map<String, dynamic> quiz;

  @override
  Widget build(BuildContext context) {
    final answers = quiz['quiz_answers'] as List?;
    final isCompleted = answers != null && answers.isNotEmpty;

    return ArenaCard(
      level: ArenaCardLevel.subtle,
      onTap: isCompleted
          ? null
          : () => context.push('/missions/quiz/${quiz['id']}', extra: quiz),
      borderColor: isCompleted ? Colors.transparent : AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isCompleted ? Icons.verified : Icons.help_center_outlined,
            color: isCompleted
                ? AppColors.mutedForeground.withValues(alpha: 0.3)
                : AppColors.primary,
            size: 32,
          ),
          const Spacer(),
          Text(
            context.getLocalizedName(quiz, 'title'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: BrandTypography.display(
              color: AppColors.foreground,
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
          if (!isCompleted)
            Text(
              'CLAIM ${quiz['reward_perfect_coins']} COINS',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _QuizHeroUhd extends StatelessWidget {
  const _QuizHeroUhd();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.missionIndigoDark, AppColors.missionPurpleDeep],
        ),
        image: const DecorationImage(
          image: AssetImage('images/quiz_hero.png'),
          fit: BoxFit.cover,
          opacity: 0.3,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'quizzes.hero_title'.tr().toUpperCase(),
              style: BrandTypography.display(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 24,
                letterSpacing: 2,
              ),
            ),
            const Text(
              'TEST YOUR IQ AND WIN BIG',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

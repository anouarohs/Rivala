import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/providers/profile_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/missions/data/missions_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/coin_balance_chip.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';

class MissionsScreen extends ConsumerWidget {
  const MissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: ArenaScaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: AppColors.background.withValues(alpha: 0.5),
              ),
            ),
          ),
          title: Text(
            'missions.title'.tr(),
            style: const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              fontFamily: 'SpaceGrotesk',
              letterSpacing: 1,
            ),
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 12),
              child: Center(child: CoinBalanceChip()),
            ),
          ],
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 4,
            dividerColor: Colors.transparent,
            labelColor: AppColors.primary,
            unselectedLabelColor:
                AppColors.mutedForeground.withValues(alpha: 0.5),
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
              letterSpacing: 1,
            ),
            tabs: [
              Tab(text: 'missions.tab_missions'.tr()),
              Tab(text: 'missions.tab_quizzes'.tr()),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _MissionsListUhd(),
            _QuizzesListUhd(),
          ],
        ),
      ),
    );
  }
}

class _MissionsListUhd extends ConsumerWidget {
  const _MissionsListUhd();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMissions = ref.watch(missionsWithProgressProvider);

    return asyncMissions.when(
      data: (missions) {
        if (missions.isEmpty) {
          return Center(
            child: Text(
              'missions.empty'.tr(),
              style: const TextStyle(color: AppColors.mutedForeground),
            ),
          );
        }

        final wcFlagAsync = ref.watch(featureFlagProvider('WC2026_mode'));
        final isWcMode = wcFlagAsync.valueOrNull == 'true';

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(missionsWithProgressProvider),
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              const SliverPadding(padding: EdgeInsets.only(top: 130)),
              SliverToBoxAdapter(
                child: _StreakBanner().animate().fadeIn(duration: 600.ms),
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
                              begin: 0.05, end: 0, curve: Curves.easeOutCubic,);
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
          colors: [Color(0xFF800000), Color(0xFFB00000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF800000).withValues(alpha: 0.3),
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
                    const Icon(Icons.emoji_events_rounded,
                        size: 24, color: Colors.white,),
                    const SizedBox(width: 12),
                    Text(
                      'QUEST TO 2026'.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'SpaceGrotesk',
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
                            : null,)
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
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          fontFamily: 'SpaceGrotesk',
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
                    child: const Text(
                      'CLAIM',
                      style: TextStyle(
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isClaiming = false);
    }
  }
}

class _StreakBanner extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final streak = profileAsync.valueOrNull?['current_streak'] as int? ?? 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ArenaCard(
        borderColor: AppColors.warning,
        glowColor: AppColors.warning.withValues(alpha: 0.1),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_fire_department_rounded,
                color: AppColors.warning,
                size: 24,
              )
                  .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),)
                  .scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.08, 1.08),
                    duration: 750.ms,
                  )
                  .then()
                  .scale(
                    end: const Offset(1, 1),
                    duration: 750.ms,
                  ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'streak.current'.tr(namedArgs: {'days': streak.toString()}),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      fontFamily: 'SpaceGrotesk',
                    ),
                  ),
                  Text(
                    'streak.bonus_today'.tr(namedArgs: {'amount': '50'}),
                    style: const TextStyle(
                      color: AppColors.warning,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                fontFamily: 'JetBrainsMono',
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
                  colors: [Color(0xFF0D47A1), AppColors.primary],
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
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizzesListUhd extends ConsumerWidget {
  const _QuizzesListUhd();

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
            style: const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w900,
              fontSize: 14,
              fontFamily: 'SpaceGrotesk',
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
          colors: [Color(0xFF1A237E), Color(0xFF311B92)],
        ),
        image: const DecorationImage(
          image: AssetImage('assets/images/quiz_hero.png'),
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
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 24,
                letterSpacing: 2,
                fontFamily: 'SpaceGrotesk',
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

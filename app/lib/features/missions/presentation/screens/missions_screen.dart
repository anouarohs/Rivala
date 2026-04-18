import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'dart:ui';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/missions/data/missions_repository.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MissionsScreen extends ConsumerWidget {
  const MissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.black.withOpacity(0.5)),
            ),
          ),
          title: Text(
            'missions.title'.tr(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              fontFamily: 'SpaceGrotesk',
              letterSpacing: 1,
            ),
          ),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 4,
            dividerColor: Colors.transparent,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.white38,
            labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
            tabs: [
              Tab(text: 'missions.tab_missions'.tr()),
              Tab(text: 'missions.tab_quizzes'.tr()),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _MissionsListUHD(),
            _QuizzesListUHD(),
          ],
        ),
      ),
    );
  }
}

class _MissionsListUHD extends ConsumerWidget {
  const _MissionsListUHD();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMissions = ref.watch(missionsWithProgressProvider);

    return asyncMissions.when(
      data: (missions) {
        if (missions.isEmpty) {
          return Center(child: Text('missions.empty'.tr(), style: const TextStyle(color: Colors.white38)));
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(missionsWithProgressProvider),
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              const SliverPadding(padding: EdgeInsets.only(top: 120)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final m = missions[index];
                      return _MissionCardUHD(mission: m);
                    },
                    childCount: missions.length,
                  ),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.white))),
    );
  }
}

class _MissionCardUHD extends ConsumerWidget {
  const _MissionCardUHD({required this.mission});
  final Map<String, dynamic> mission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = mission['is_completed'] as bool;
    final isClaimed = mission['coins_claimed'] as bool;
    final progress = mission['progress'] as int;
    final target = mission['target'] as int;
    final pct = (progress / target).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isCompleted && !isClaimed 
                    ? AppColors.primary.withOpacity(0.3) 
                    : Colors.white.withOpacity(0.05),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (isCompleted ? AppColors.primary : Colors.white10).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isCompleted ? Icons.check_circle : Icons.star_border,
                        color: isCompleted ? AppColors.primary : Colors.white38,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.getLocalizedName(mission, 'name'),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, fontFamily: 'SpaceGrotesk'),
                          ),
                          Text(
                            context.getLocalizedName(mission, 'description'),
                            style: const TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    if (isCompleted && !isClaimed)
                      ElevatedButton(
                        onPressed: () => _claim(context, ref),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: Text('missions.claim'.tr(), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.black, fontSize: 10)),
                      ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
                  ],
                ),
                const SizedBox(height: 20),
                _UHDProgressBar(pct: pct, label: '$progress / $target'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _UHDRewardChip(icon: Icons.toll, value: mission['reward_coins'], color: Colors.amber),
                    const SizedBox(width: 12),
                    _UHDRewardChip(icon: Icons.bolt, value: mission['reward_xp'], color: Colors.blue),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Future<void> _claim(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(missionsRepositoryProvider).claimReward(
        mission['id'] as String, 
        mission['period_key'] as String
      );
      ref.invalidate(missionsWithProgressProvider);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}

class _UHDProgressBar extends StatelessWidget {
  const _UHDProgressBar({required this.pct, required this.label});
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
            Text(label, style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono')),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(10)),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: pct,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(colors: [Color(0xFF0D47A1), AppColors.primary]),
                boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UHDRewardChip extends StatelessWidget {
  const _UHDRewardChip({required this.icon, required this.value, required this.color});
  final IconData icon;
  final dynamic value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (value == null || value == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(
            '+$value',
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono'),
          ),
        ],
      ),
    );
  }
}

class _QuizzesListUHD extends ConsumerWidget {
  const _QuizzesListUHD();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncQuizzes = ref.watch(activeQuizzesProvider);

    return asyncQuizzes.when(
      data: (quizzes) {
        if (quizzes.isEmpty) {
          return Center(child: Text('quizzes.empty'.tr(), style: const TextStyle(color: Colors.white38)));
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(activeQuizzesProvider),
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              const SliverPadding(padding: EdgeInsets.only(top: 110)),
              const SliverToBoxAdapter(child: _QuizHeroUHD()),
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
                      final q = quizzes[index];
                      return _QuizCardUHD(quiz: q);
                    },
                    childCount: quizzes.length,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.white))),
    );
  }
}

class _QuizCardUHD extends StatelessWidget {
  const _QuizCardUHD({required this.quiz});
  final Map<String, dynamic> quiz;

  @override
  Widget build(BuildContext context) {
    final answers = quiz['quiz_answers'] as List?;
    final isCompleted = answers != null && answers.isNotEmpty;

    return GestureDetector(
      onTap: isCompleted ? null : () => context.push('/profile/missions/quiz/${quiz['id']}', extra: quiz),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isCompleted ? Colors.transparent : AppColors.primary.withOpacity(0.2)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isCompleted ? Icons.verified : Icons.help_center_outlined,
              color: isCompleted ? Colors.white24 : AppColors.primary,
              size: 32,
            ),
            const Spacer(),
            Text(
              context.getLocalizedName(quiz, 'title'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, fontFamily: 'SpaceGrotesk'),
            ),
            if (!isCompleted)
              Text(
                'CLAIM ${quiz['reward_perfect_coins']} COINS',
                style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.black, letterSpacing: 1),
              ),
          ],
        ),
      ),
    ).animate().scale(duration: 300.ms);
  }
}

class _QuizHeroUHD extends StatelessWidget {
  const _QuizHeroUHD();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(colors: [Color(0xFF1A237E), Color(0xFF311B92)]),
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
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: 2, fontFamily: 'SpaceGrotesk'),
            ),
            Text(
              'TEST YOUR IQ & WIN BIG',
              style: TextStyle(color: AppColors.primary.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 2),
            ),
          ],
        ),
      ),
    );
  }
}

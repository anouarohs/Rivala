import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/leaderboard/presentation/widgets/arena_cup_reward_dialog.dart';
import 'package:rivala/features/profile/data/avatar_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/global_arena_hud.dart';

class TournamentHubScreen extends ConsumerStatefulWidget {
  const TournamentHubScreen({super.key});

  @override
  ConsumerState<TournamentHubScreen> createState() =>
      _TournamentHubScreenState();
}

class _TournamentHubScreenState extends ConsumerState<TournamentHubScreen> {
  late Timer _timer;
  Duration _timeLeft = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateTimeLeft();
    _timer =
        Timer.periodic(const Duration(minutes: 1), (_) => _updateTimeLeft());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateTimeLeft() {
    final now = DateTime.now();
    // Calculate next Sunday at 23:59:59
    var daysUntilSunday = DateTime.sunday - now.weekday;
    if (daysUntilSunday < 0) daysUntilSunday += 7;

    final nextSunday =
        DateTime(now.year, now.month, now.day + daysUntilSunday, 23, 59, 59);
    setState(() {
      _timeLeft = nextSunday.difference(now);
    });
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserProvider)?.id;
    final profileAsync =
        userId != null ? ref.watch(profileProvider(userId)) : null;
    final profile = profileAsync?.valueOrNull as TipsterProfile?;
    final divisionName = (profile?.divisionLabel ?? 'ELITE').toUpperCase();

    final days = _timeLeft.inDays;
    final hours = _timeLeft.inHours % 24;
    final minutes = _timeLeft.inMinutes % 60;

    return ArenaScaffold(
      showBackButton: true,
      body: Stack(
        children: [
          // 1. Glory Background Glow
          Positioned(
            top: -100,
            left: 0,
            right: 0,
            child: Container(
              height: 400,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.15),
                    Colors.transparent
                  ],
                  radius: 1.2,
                ),
              ),
            ),
          ),

          CustomScrollView(
            slivers: [
              // 2. Header: Arena Cup Title
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
                  child: Column(
                    children: [
                      const GlobalArenaHud(),
                      const SizedBox(height: 32),
                      const Icon(Icons.emoji_events_rounded,
                              color: AppColors.primary, size: 80)
                          .animate(onPlay: (c) => c.repeat())
                          .shimmer(duration: 3.seconds),
                      const SizedBox(height: 16),
                      Text(
                        'WEEKLY ARENA CUP'.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'SpaceGrotesk',
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        'DIVISION : $divisionName ARENA'.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'JetBrainsMono',
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Grand Countdown
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ArenaCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text(
                          'FIN DE LA SESSION DANS',
                          style: TextStyle(
                              color: AppColors.mutedForeground,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _HubTimerSegment(
                                value: days.toString().padLeft(2, '0'),
                                label: 'JOURS'),
                            const _HubTimerSeparator(),
                            _HubTimerSegment(
                                value: hours.toString().padLeft(2, '0'),
                                label: 'HEURES'),
                            const _HubTimerSeparator(),
                            _HubTimerSegment(
                                value: minutes.toString().padLeft(2, '0'),
                                label: 'MINUTES'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 4. Claim Rewards Button
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: ElevatedButton(
                      onPressed: () => ArenaCupRewardDialog.show(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('CLAIM YOUR REWARDS'.toUpperCase(),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                  fontSize: 14)),
                          const Text('SESSION TERMINÉE',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                  fontSize: 9,
                                  color: Colors.white70)),
                        ],
                      ),
                    ),
                  )
                      .animate(onPlay: (c) => c.repeat())
                      .shimmer(duration: 2.seconds),
                ),
              ),

              // 5. Prizes Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 16),
                  child: Text(
                    'RÉCOMPENSES DE STATUT'.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: SizedBox(
                  height: 240,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: const [
                      _PrizeCard(
                        rank: 'TOP 1',
                        title: "CHELICE D'OR",
                        reward: '50 000 COINS',
                        badgeIcon: Icons.workspace_premium,
                        color: AppColors.primary,
                      ),
                      _PrizeCard(
                        rank: 'TOP 10',
                        title: "ÉPÉE D'ARGENT",
                        reward: '15 000 COINS',
                        badgeIcon: Icons.auto_awesome,
                        color: AppColors.podiumSilver,
                      ),
                      _PrizeCard(
                        rank: 'TOP 50',
                        title: 'BOUCLIER BRONZE',
                        reward: '5 000 COINS',
                        badgeIcon: Icons.military_tech,
                        color: AppColors.podiumBronze,
                      ),
                    ],
                  ),
                ),
              ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 60)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrizeCard extends StatelessWidget {
  const _PrizeCard({
    required this.rank,
    required this.title,
    required this.reward,
    required this.badgeIcon,
    required this.color,
  });

  final String rank;
  final String title;
  final String reward;
  final IconData badgeIcon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: ArenaCard(
        borderColor: color.withValues(alpha: 0.3),
        glowColor: color.withValues(alpha: 0.05),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(rank,
                  style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'JetBrainsMono')),
            ),
            const SizedBox(height: 20),
            Icon(badgeIcon, color: color, size: 48)
                .animate(onPlay: (c) => c.repeat())
                .scale(
                    duration: 1.seconds,
                    begin: const Offset(1, 1),
                    end: const Offset(1.1, 1.1),
                    curve: Curves.easeInOut)
                .then()
                .scale(
                    duration: 1.seconds,
                    begin: const Offset(1.1, 1.1),
                    end: const Offset(1, 1),
                    curve: Curves.easeInOut),
            const SizedBox(height: 20),
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'SpaceGrotesk')),
            Text(reward,
                style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5)),
          ],
        ),
      ),
    );
  }
}

class _HubTimerSegment extends StatelessWidget {
  const _HubTimerSegment({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                fontFamily: 'JetBrainsMono')),
        Text(label,
            style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 8,
                fontWeight: FontWeight.w900,
                letterSpacing: 1)),
      ],
    );
  }
}

class _HubTimerSeparator extends StatelessWidget {
  const _HubTimerSeparator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Text(':',
          style: TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 24,
              fontWeight: FontWeight.w900)),
    );
  }
}

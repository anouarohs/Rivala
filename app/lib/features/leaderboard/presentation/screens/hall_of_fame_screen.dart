import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/features/profile/presentation/widgets/elite_member_card_widget.dart';

class HallOfFameScreen extends ConsumerWidget {
  const HallOfFameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pastAsync = ref.watch(pastTournamentsProvider);

    return ArenaScaffold(
      showBackButton: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'HALL OF FAME'.toUpperCase(),
          style: const TextStyle(
            color: AppColors.foreground,
            fontWeight: FontWeight.w900,
            fontSize: 20,
            fontFamily: 'SpaceGrotesk',
            letterSpacing: 2,
          ),
        ),
      ),
      body: pastAsync.when(
        data: (tournaments) {
          if (tournaments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.emoji_events_outlined, size: 80, color: AppColors.mutedForeground.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  const Text(
                    'L\'HISTOIRE S\'ÉCRIT AUJOURD\'HUI',
                    style: TextStyle(color: AppColors.mutedForeground, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'LES LÉGENDES DE L\'ARÈNE',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 480,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: tournaments.length,
                    itemBuilder: (context, index) {
                      final t = tournaments[index];
                      // For mock, we fetch the winner of this scope
                      return _LegendSessionItem(scope: t['scope'], date: t['created_at']);
                    },
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

class _LegendSessionItem extends ConsumerWidget {
  const _LegendSessionItem({required this.scope, required this.date});
  final String scope;
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final winnerAsync = ref.watch(leaderboardProvider(scope));

    return winnerAsync.when(
      data: (entries) {
        if (entries.isEmpty) return const SizedBox.shrink();
        final champion = entries.first;

        return Container(
          width: 320,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              ArenaCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      scope.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                    Text(
                      DateFormat('MMMM yyyy').format(DateTime.parse(date)).toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.3),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    EliteMemberCardWidget(
                      displayName: champion.displayName,
                      division: champion.division ?? 'rookie',
                      xp: 12500, // Mock XP for legend
                      memberSince: 'JAN 2024',
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _StatBox(label: 'POINTS', value: champion.points.toStringAsFixed(0)),
                        const SizedBox(width: 24),
                        _StatBox(label: 'WR', value: '${champion.winRate.toStringAsFixed(0)}%'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox(width: 320, child: Center(child: CircularProgressIndicator())),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.mutedForeground, fontSize: 8, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono')),
      ],
    );
  }
}

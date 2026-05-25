import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/presentation/widgets/elite_member_card.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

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
          style: BrandTypography.display(
            color: AppColors.foreground,
            fontWeight: FontWeight.w900,
            fontSize: 20,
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
                  Icon(Icons.emoji_events_outlined,
                      size: 80,
                      color: AppColors.mutedForeground.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),
                  const Text(
                    "L'HISTOIRE S'ÉCRIT AUJOURD'HUI",
                    style: TextStyle(
                        color: AppColors.mutedForeground,
                        fontWeight: FontWeight.bold),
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    "LES LÉGENDES DE L'ARÈNE",
                    style: BrandTypography.mono(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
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
                      return _LegendSessionItem(
                        scope: t['scope'] as String? ?? 'ELITE',
                        date: t['created_at'] as String? ?? '',
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 3,
          itemBuilder: (_, __) => const Padding(
            padding: EdgeInsets.only(right: 12),
            child: ShimmerCard(
              width: 320,
              height: 280,
              margin: EdgeInsets.zero,
              borderRadius: 24,
            ),
          ),
        ),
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
                      style: BrandTypography.mono(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      DateFormat('MMMM yyyy')
                          .format(DateTime.parse(date))
                          .toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    EliteMemberCardWidget(
                      profile: champion,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _StatBox(
                            label: 'POINTS',
                            value: champion.points.toStringAsFixed(0)),
                        const SizedBox(width: 24),
                        _StatBox(
                            label: 'WR',
                            value: '${champion.winRate.toStringAsFixed(0)}%'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const ShimmerCard(
        width: 320,
        height: 280,
        margin: EdgeInsets.zero,
        borderRadius: 24,
      ),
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
        Text(label,
            style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 8,
                fontWeight: FontWeight.bold)),
        Text(value,
            style: BrandTypography.mono(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            )),
      ],
    );
  }
}

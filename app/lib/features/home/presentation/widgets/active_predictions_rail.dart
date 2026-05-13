import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/home/presentation/widgets/section_header.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

/// S74.7bis Pass B — Active Predictions Rail.
///
/// Shows the user's own pending/active predictions in a horizontal scroll.
/// SizedBox.shrink() if 0 active picks (LAW-28).
class ActivePredictionsRail extends ConsumerWidget {
  const ActivePredictionsRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(myPredictionHistoryProvider);

    return historyAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (predictions) {
        // Filter active/pending picks only
        final active = predictions
            .where((p) {
              final status = p['status'] as String? ?? '';
              final outcome = p['outcome'] as String?;
              return status == 'pending' ||
                  status == 'active' ||
                  (outcome == null && status != 'settled');
            })
            .take(10)
            .toList();

        if (active.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader('MES PRONOS'),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
                itemCount: active.length,
                itemBuilder: (context, index) {
                  return _ActivePickCard(
                    pick: active[index],
                    onTap: () {
                      final matchId = active[index]['match_id'] as String?;
                      if (matchId != null) {
                        ref.read(analyticsServiceProvider).track(
                          'home.active_pick_tapped',
                          props: {'pick_id': active[index]['id']},
                        );
                        context.push('/match/$matchId');
                      }
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ActivePickCard extends StatelessWidget {
  const _ActivePickCard({required this.pick, required this.onTap});
  final Map<String, dynamic> pick;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final matchData = pick['matches'] as Map<String, dynamic>?;
    final homeTeam = (matchData?['home_team_name_fr'] ??
        matchData?['home_team_name_en'] ??
        matchData?['home_team_name'] ??
        'Home') as String;
    final awayTeam = (matchData?['away_team_name_fr'] ??
        matchData?['away_team_name_en'] ??
        matchData?['away_team_name'] ??
        'Away') as String;
    final pickValue = pick['pick_value'] as String? ?? '?';
    final potentialReward = pick['potential_reward'] as num? ?? 0;
    final outcome = pick['outcome'] as String?;

    // Status display
    final statusText = outcome == 'won'
        ? 'GAGNÉ ✓'
        : outcome == 'lost'
            ? 'PERDU ✗'
            : 'EN COURS';
    final statusColor = outcome == 'won'
        ? AppColors.profit
        : outcome == 'lost'
            ? AppColors.loss
            : AppColors.warning;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsetsDirectional.only(end: 10),
        child: ArenaCard(
          padding: const EdgeInsets.all(12),
          level: ArenaCardLevel.standard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Teams
              Text(
                '$homeTeam vs $awayTeam',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 11,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              // Pick badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  pickValue.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const Spacer(),
              // Status + reward
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    statusText,
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                  if (outcome == null && potentialReward > 0)
                    Text(
                      '+$potentialReward 🪙',
                      style: const TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 9,
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

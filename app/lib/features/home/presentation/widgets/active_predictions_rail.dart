import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/home/presentation/widgets/section_header.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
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
    // S118 (F5) — was hardcoded FR-first even though the nested `matches`
    // select carries all three locales (prediction_repository.dart:97-113).
    // `getLocalizedName` respects the active locale and falls back to EN
    // then to the base column, matching S118 doctrine.
    final homeTeam = matchData == null
        ? 'Home'
        : context.getLocalizedName(matchData, 'home_team_name').isNotEmpty
            ? context.getLocalizedName(matchData, 'home_team_name')
            : 'Home';
    final awayTeam = matchData == null
        ? 'Away'
        : context.getLocalizedName(matchData, 'away_team_name').isNotEmpty
            ? context.getLocalizedName(matchData, 'away_team_name')
            : 'Away';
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
                style: BrandTypography.display(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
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
                  style: BrandTypography.mono(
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
                    style: BrandTypography.mono(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                  if (outcome == null && potentialReward > 0)
                    Text(
                      '+$potentialReward',
                      // S100 Scoreboard Numerals — potential reward amount.
                      style: BrandTypography.speed(
                        fontSize: 9,
                        color: AppColors.primary,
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

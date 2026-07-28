import 'package:easy_localization/easy_localization.dart';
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
            // S119 — était en dur en français sur une UI dont la langue
            // primaire est l'anglais (constaté à l'écran par le founder).
            SectionHeader('home.my_picks'.tr()),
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

/// Rend le `pick_value` jsonb en libellé court.
///
/// Formes connues (prediction.dart:46) : `{side:'home'|'draw'|'away'}`,
/// `{side:'over'|'under'}`, `{score:'2-1'}`. Tolère aussi une String nue au
/// cas où une source ancienne en renverrait une — on ne veut plus JAMAIS
/// qu'un écran entier saute pour un champ mal typé.
@visibleForTesting
String readPickValueForTest(Object? raw) => _readPickValue(raw);

String _readPickValue(Object? raw) {
  if (raw is String) return raw;
  if (raw is Map) {
    final m = raw.cast<String, dynamic>();
    final side = m['side'] ?? m['selection'] ?? m['outcome'];
    if (side is String && side.isNotEmpty) {
      // Idem hub Pronos : `side` couvre plusieurs marchés. Un « yes » ou
      // un « over » nu, sans son marché, n'est pas lisible — on préfère le
      // point d'interrogation, qui au moins ne prétend rien.
      return switch (side) {
        'home' => '1',
        'draw' => 'X',
        'away' => '2',
        _ => '?',
      };
    }
    final score = m['score'];
    if (score is String && score.isNotEmpty) return score;
  }
  return '?';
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
    // S119 — BUG DE PRODUCTION, trouvé en regardant l'app tourner.
    // `pick_value` est du **jsonb** (0001_initial_schema.sql:65), donc une Map
    // côté client — `{side:'home'} | {side:'over'} | {score:'2-1'}`
    // (prediction.dart:46). Le cast `as String?` levait
    //   TypeError: ConstantStringMap<String, dynamic> is not a subtype of String?
    // à chaque carte, et l'ErrorWidget remplaçait tout le rail par un pavé
    // d'erreur sur l'accueil. Ça touchait la PROD, pas seulement la démo :
    // tout utilisateur ayant un prono en cours le voyait. Aucun des 343 tests
    // ne le couvrait — seul l'écran l'a montré.
    final pickValue = _readPickValue(pick['pick_value']);
    final potentialReward = pick['potential_reward'] as num? ?? 0;
    final outcome = pick['outcome'] as String?;

    // Status display — le libellé était en dur en français sur un rail que
    // TOUS les utilisateurs voient dès l'accueil : un anglophone lisait
    // « GAGNÉ ✓ », un arabophone aussi. Le glyphe reste dans la clé, il est
    // muet et se lit dans les trois langues.
    final statusText = switch (outcome) {
      'won' => 'predict.status.won'.tr(),
      'lost' => 'predict.status.lost'.tr(),
      _ => 'predict.status.in_play'.tr(),
    };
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
          // S119 — `mainAxisSize.min` + `Spacer()` est contradictoire : le
          // Spacer réclame l'espace libre que `min` refuse de prendre. La
          // carte vit déjà dans un rail de hauteur fixe (100 px), donc on
          // laisse la Column occuper cette hauteur et on garde le Spacer.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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

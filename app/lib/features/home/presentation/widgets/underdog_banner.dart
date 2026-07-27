import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/demo/demo_mode.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

/// S80.3 — Underdog of the Day banner.
///
/// Shows the daily top FREE tipster on the home screen.
/// Promotes organic discovery without pay-to-win.
/// SizedBox.shrink() if no underdog today (LAW-28).
class UnderdogBanner extends ConsumerWidget {
  const UnderdogBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final underdogAsync = ref.watch(_underdogTodayProvider);

    return underdogAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (underdog) {
        if (underdog == null) return const SizedBox.shrink();

        final username = underdog['username'] as String? ?? '';
        final winRate =
            (underdog['win_rate_7d'] as num?)?.toStringAsFixed(0) ?? '—';
        final streak = underdog['current_streak'] as int? ?? 0;
        final userId = underdog['user_id'] as String?;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: GestureDetector(
            onTap: () {
              if (userId != null) {
                context.push('/explore/tipster/$userId');
              }
            },
            child: ArenaCard(
              level: ArenaCardLevel.standard,
              glowColor: AppColors.profit.withValues(alpha: 0.15),
              borderColor: AppColors.profit.withValues(alpha: 0.3),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Trophy icon
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.profit.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.profit.withValues(alpha: 0.3),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.auto_awesome_rounded,
                        size: 20, color: AppColors.profit),
                  ),
                  const SizedBox(width: 12),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(
                              // S119 — etait en dur en francais sur une UI
                              // dont la langue primaire est l'anglais.
                              'home.underdog_of_the_day'.tr(),
                              style: BrandTypography.mono(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.profit,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.profit.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'FREE',
                                style: BrandTypography.mono(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.profit,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '@$username',
                          style: BrandTypography.display(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Stats
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$winRate%',
                        style: BrandTypography.mono(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.profit,
                        ),
                      ),
                      if (streak > 0)
                        Text(
                          '$streak',
                          style: BrandTypography.mono(
                            fontSize: 12,
                            color: AppColors.warning,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.mutedForeground,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Provider that fetches today's underdog from the DB.
final _underdogTodayProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) {
  // S119 — sans session la bannière disparaissait (encore un blanc sur
  // l'accueil en LOCAL_VIEW).
  return ref.demoData(
    demo: () => DemoFixtures.underdogToday,
    live: () async {
      final supabase = ref.watch(supabaseClientProvider);
      final today = DateTime.now().toIso8601String().substring(0, 10);

      final response = await supabase
          .from('underdog_daily')
          .select()
          .eq('awarded_at', today)
          .maybeSingle();

      return response;
    },
  );
});

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/features/home/presentation/widgets/section_header.dart';
import 'package:rivala/features/stands/data/stand_repository.dart';
import 'package:rivala/features/stands/presentation/widgets/stand_widgets.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/features/tipsters/presentation/widgets/tipster_card.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// Horizontal rail of the top tipsters this week, with optional sponsored
/// stand card slot. Enforces the S80.5 rule: max 30% sponsored ratio
/// (1 sponsored : 3 organic) — if a homepage_hero stand is active, it
/// takes index 0 and the organic tipster count drops from 4 to 3.
///
/// Extracted from home_screen.dart in v18.0.10 (pure cut, no behavioural
/// change).
class TopTipsterBar extends ConsumerWidget {
  const TopTipsterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tipstersAsync = ref.watch(top7dTipstersProvider);
    final sponsoredStandAsync =
        ref.watch(activeStandsProvider('homepage_hero'));
    final sponsoredStand = switch (sponsoredStandAsync.valueOrNull) {
      final stands? when stands.isNotEmpty => stands.first,
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'home.tipsters_section'.tr(),
          onAction: () => context.push('/explore'),
        ),
        SizedBox(
          height: 240,
          child: tipstersAsync.when(
            data: (tipsters) {
              if (tipsters.isEmpty) {
                if (sponsoredStand == null) {
                  return const SizedBox.shrink();
                }
              }

              // S80.5: Enforce 30% max sponsored ratio (1 sponsored : 3 organic)
              final visibleTipsters =
                  tipsters.take(sponsoredStand == null ? 4 : 3).toList();
              final itemCount =
                  visibleTipsters.length + (sponsoredStand == null ? 0 : 1);

              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: itemCount,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  if (sponsoredStand != null && index == 0) {
                    return SizedBox(
                      width: 280,
                      child: StandFeedCard(
                        stand: sponsoredStand,
                        onImpression: () {
                          ref.read(standsRepositoryProvider).trackImpression(
                                sponsoredStand.id,
                                source: 'home_tipster_bar',
                              );
                        },
                        onTap: () => showStandLinksSheet(
                          context,
                          ref,
                          sponsoredStand,
                        ),
                      ),
                    );
                  }

                  final tipsterIndex =
                      sponsoredStand == null ? index : index - 1;
                  return SizedBox(
                    width: 280,
                    child: TipsterCard(
                      tipster: visibleTipsters[tipsterIndex],
                      onTap: () => context.push(
                        '/explore/tipster/${visibleTipsters[tipsterIndex].userId}',
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: const [
                ShimmerCard(
                  width: 280,
                  height: 220,
                  margin: EdgeInsets.zero,
                  borderRadius: 20,
                ),
                SizedBox(width: 12),
                ShimmerCard(
                  width: 280,
                  height: 220,
                  margin: EdgeInsets.zero,
                  borderRadius: 20,
                ),
              ],
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

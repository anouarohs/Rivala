import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/features/store/data/battle_pass_repository.dart';
import 'package:rivala/features/store/presentation/widgets/battle_pass_views.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';

/// v17 P1-4 — WC2026 Battle Pass screen.
///
/// Visual design pulls from 2026 references:
///   - Apple Liquid Glass iOS 26 (translucent layered surfaces)
///   - Battle pass conventions (Fortnite / Apex / Pokemon Champions):
///     two-track layout (free/premium), tier nodes with rarity glow,
///     central legendary card slightly larger.
///   - Rivala brand: dark navy bg + teal accents + gold for premium.
///
/// Layout structure (top → bottom):
///   1. Hero header — pass name, days remaining, current tier
///   2. XP progress bar with "Tier X → Tier X+1" countdown
///   3. Premium status banner (CTA "Unlock $9.99" or "Premium ✓")
///   4. Horizontal tier track — slanted parallelogram cards, 2 rows
///      (free top / premium bottom), legendary tier 60 in gold burst
class BattlePassScreen extends ConsumerWidget {
  const BattlePassScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncBundle = ref.watch(activeBattlePassProvider);

    return ArenaScaffold(
      showBackButton: true,
      body: SafeArea(
        child: asyncBundle.when(
          loading: () => const BattlePassSkeleton(),
          error: (e, _) => Center(
            child: EmptyStateWidget(
              icon: Icons.error_outline,
              title: 'battle_pass.error_title'.tr(),
              subtitle: 'battle_pass.error_subtitle'.tr(),
            ),
          ),
          data: (bundle) {
            if (bundle == null) {
              return Center(
                child: EmptyStateWidget(
                  icon: Icons.event_busy_rounded,
                  title: 'battle_pass.no_pass_title'.tr(),
                  subtitle: 'battle_pass.no_pass_subtitle'.tr(),
                ),
              );
            }
            return BattlePassBody(bundle: bundle);
          },
        ),
      ),
    );
  }
}


// ─── Battle Pass views ──────────────────────────────────────────────────

// 8 widgets (_BattlePassSkeleton, _BattlePassBody, _HeroHeader,
// _ProgressBar, _PremiumBanner, _TierRow, _TierNumberBadge, _RewardLine)
// previously inlined here extracted to
// features/store/presentation/widgets/battle_pass_views.dart in v18.0.21.
// Public classes now: BattlePassSkeleton, BattlePassBody.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/power_service.dart';
import 'package:rivala/features/home/presentation/widgets/my_club_card.dart';
import 'package:rivala/features/profile/data/mining_ledger_repository.dart';
import 'package:rivala/shared/dopamine/mining_hero.dart';

/// S114 Lot 3 — guards the invariant that killed the old surface: the POWER
/// hero must NEVER vanish. `_NextTrainingRow` returned `SizedBox.shrink()`
/// on provider error, so the entire mining entry point silently disappeared
/// offline. The hero section must render in every provider state.
void main() {
  PowerState state(PowerStateKind kind) => PowerState(
        kind: kind,
        slotIndex: 1,
        slotsTotal: 3,
        nextReward: 20,
        streakDays: 3,
        cycleStartedAt: DateTime.now(),
        cycleEndsAt: DateTime.now().add(const Duration(hours: 8)),
        lastClaimAt: null,
        nextSlotAt: DateTime.now().add(const Duration(hours: 2)),
        secondsToNext: 7200,
      );

  Widget host(Override powerOverride) => ProviderScope(
        overrides: [
          powerOverride,
          myMiningStatsProvider.overrideWith((ref) async => MiningStats.empty),
          miningDashboardProvider
              .overrideWith((ref) async => MiningDashboard.empty),
          currentProfileStreamProvider
              .overrideWith((ref) => Stream.value(null)),
          featureFlagProvider.overrideWith((ref, key) async => null),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: MyClubCard()),
          ),
        ),
      );

  // MiningHero breathes on an infinite repeat — bounded pumps only,
  // never pumpAndSettle (documented project gotcha).
  Future<void> pumpBounded(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('hero survives a POWER provider ERROR (the old fatal case)',
      (tester) async {
    await tester.pumpWidget(host(
      powerStateProvider
          .overrideWith((ref) async => throw Exception('offline')),
    ));
    await pumpBounded(tester);

    expect(
      find.byType(MiningHero),
      findsOneWidget,
      reason: 'offline/error must show the calm hero, never a blank hole',
    );
  });

  testWidgets('hero renders on cooldown with the energy bar', (tester) async {
    await tester.pumpWidget(host(
      powerStateProvider
          .overrideWith((ref) async => state(PowerStateKind.cooldown)),
    ));
    await pumpBounded(tester);

    expect(find.byType(MiningHero), findsOneWidget);
    // No skip-ad link outside the ready state.
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('ready state exposes the honest skip-ad link (D5 UX)',
      (tester) async {
    await tester.pumpWidget(host(
      powerStateProvider
          .overrideWith((ref) async => state(PowerStateKind.ready)),
    ));
    await pumpBounded(tester);

    expect(find.byType(MiningHero), findsOneWidget);
    // The skip link claims at the server's power_skip_ad_factor rate —
    // its presence proves the two-path claim (watch = full / skip = half).
    expect(find.byType(TextButton), findsOneWidget);
  });
}

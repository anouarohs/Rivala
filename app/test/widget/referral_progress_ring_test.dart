import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/profile/data/referrals_repository.dart';
import 'package:rivala/features/profile/presentation/widgets/referral_progress_ring.dart';

import '../helpers/pump_app.dart';

void main() {
  group('ReferralProgressRing', () {
    testWidgets('renders next-milestone copy when below threshold',
        (tester) async {
      await pumpApp(
        tester,
        overrides: [
          myReferralStatsProvider.overrideWith(
            (ref) async => const ReferralStats(
              confirmedCount: 2,
              pendingCount: 1,
              lifetimeEarned: 1000,
            ),
          ),
        ],
        child: const Center(child: ReferralProgressRing()),
      );

      // Let the FutureProvider resolve + the tween animate to its end.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));

      expect(find.text('NEXT MILESTONE'), findsOneWidget);
      expect(find.text('MILESTONE UNLOCKED'), findsNothing);
      expect(find.text('5 friends → +5000 R-Coins'), findsOneWidget);
      // Centre counter shows confirmed / milestone.
      expect(find.text('2'), findsOneWidget);
      expect(find.text('/ 5'), findsOneWidget);
      // Pending tail rendered when pendingCount > 0.
      expect(find.text('1 signed up — waiting first pick'), findsOneWidget);
    });

    testWidgets('flips to MILESTONE UNLOCKED when threshold reached',
        (tester) async {
      await pumpApp(
        tester,
        overrides: [
          myReferralStatsProvider.overrideWith(
            (ref) async => const ReferralStats(
              confirmedCount: 5,
              pendingCount: 0,
              lifetimeEarned: 7500,
            ),
          ),
        ],
        child: const Center(child: ReferralProgressRing()),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));

      expect(find.text('MILESTONE UNLOCKED'), findsOneWidget);
      expect(find.text('NEXT MILESTONE'), findsNothing);
      expect(find.text('+5000 R-Coins claimed'), findsOneWidget);
      // Pending tail must NOT appear when pendingCount == 0.
      expect(
        find.textContaining('signed up — waiting first pick'),
        findsNothing,
      );
    });

    testWidgets('uses zero-state defaults while the provider is loading',
        (tester) async {
      // A Completer-style override that never resolves keeps the
      // FutureProvider in `loading` and forces the loading branch to render.
      final completer = Completer<ReferralStats>();
      await pumpApp(
        tester,
        overrides: [
          myReferralStatsProvider.overrideWith((ref) => completer.future),
        ],
        child: const Center(child: ReferralProgressRing()),
      );

      // Pump a frame so the widget builds, but do NOT pump 900ms — we want
      // to assert the zero-state defaults, not the resolved value.
      await tester.pump();

      // Loading branch renders the ring with zero stats: "0 / 5".
      expect(find.text('0'), findsOneWidget);
      expect(find.text('/ 5'), findsOneWidget);
      expect(find.text('NEXT MILESTONE'), findsOneWidget);

      // Close the completer so pending timers don't leak across tests.
      completer.complete(
        const ReferralStats(
          confirmedCount: 0,
          pendingCount: 0,
          lifetimeEarned: 0,
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders nothing when the provider errors out',
        (tester) async {
      await pumpApp(
        tester,
        overrides: [
          myReferralStatsProvider.overrideWith(
            (ref) async => throw StateError('boom'),
          ),
        ],
        child: const Center(child: ReferralProgressRing()),
      );

      await tester.pump();

      // Error branch returns SizedBox.shrink — no copy reaches the tree.
      expect(find.text('NEXT MILESTONE'), findsNothing);
      expect(find.text('MILESTONE UNLOCKED'), findsNothing);
      expect(find.byType(ReferralProgressRing), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/club_crest_premium.dart';

import '../helpers/pump_app.dart';

void main() {
  group('ClubCrestPremium', () {
    testWidgets('renders at the md size token by default', (tester) async {
      await pumpApp(
        tester,
        child: const Center(
          child: ClubCrestPremium(asset: 'assets/clubs/svg/barcelona.svg'),
        ),
      );
      expect(find.byType(ClubCrestPremium), findsOneWidget);
      // md = 48 + chrome ring (48 * 0.06 * 2 ≈ 5.76) → ~53.76 total.
      final size = tester.getSize(find.byType(ClubCrestPremium));
      expect(size.width, greaterThan(48));
      expect(size.width, lessThan(60));
    });

    testWidgets('xs size token is smaller than lg', (tester) async {
      await pumpApp(
        tester,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClubCrestPremium(
              asset: 'assets/clubs/svg/ajax.svg',
              size: ClubCrestSize.xs,
              enableHalo: false,
            ),
            ClubCrestPremium(
              asset: 'assets/clubs/svg/ajax.svg',
              size: ClubCrestSize.lg,
              enableHalo: false,
            ),
          ],
        ),
      );
      final crests = find.byType(ClubCrestPremium);
      expect(crests, findsNWidgets(2));
      final xsSize = tester.getSize(crests.at(0));
      final lgSize = tester.getSize(crests.at(1));
      expect(xsSize.width, lessThan(lgSize.width));
    });

    testWidgets('tier ring renders without throwing', (tester) async {
      await pumpApp(
        tester,
        child: const Center(
          child: ClubCrestPremium(
            asset: 'assets/clubs/svg/al_hilal.svg',
            tier: ClubCrestTier.gold,
          ),
        ),
      );
      expect(find.byType(ClubCrestPremium), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('onTap wraps in a tappable + fires', (tester) async {
      var tapped = false;
      await pumpApp(
        tester,
        child: Center(
          child: ClubCrestPremium(
            asset: 'assets/clubs/svg/atletico_madrid.svg',
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.tap(find.byType(ClubCrestPremium));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('size tokens expose expected pixel values', (tester) async {
      expect(ClubCrestSize.xs.size, 24);
      expect(ClubCrestSize.sm.size, 32);
      expect(ClubCrestSize.md.size, 48);
      expect(ClubCrestSize.lg.size, 64);
      expect(ClubCrestSize.xl.size, 96);
      expect(ClubCrestSize.hero.size, 128);
    });
  });
}

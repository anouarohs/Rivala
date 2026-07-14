import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/dopamine/mining_hero.dart';

import '../helpers/load_fonts.dart';

void main() {
  setUpAll(loadRivalaFonts);

  // S112 — the mining hero coin (ready state) on the app canvas.
  testWidgets('MiningHero ready', skip: !Platform.isWindows, (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF050E12),
          body: Center(
            child: MiningHero(
              energy: 0.62,
              ready: true,
              label: 'CHARGE NOW',
              onCharge: () {},
            ),
          ),
        ),
      ),
    );
    // Bounded pump (breathing controller repeats forever — never settle).
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(
      find.byType(MiningHero),
      matchesGoldenFile('goldens/mining_hero.png'),
    );
    // Dispose the tree so the repeating controller's timer is cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/primitives/rivala_badge.dart';

import '../helpers/load_fonts.dart';

void main() {
  setUpAll(loadRivalaFonts);

  // S114 — Claude Design V2 badges wired into RivalaBadge.
  // Proves the ladder: grid vectors (earned + locked) across rarities.
  testWidgets('Badges V2 grid', skip: !Platform.isWindows, (tester) async {
    const codes = <String>[
      'streak_365', // legendary
      'div_ultra', // epic (the ONE purple exception lives in div_ultra)
      'derby_night', // rare
      'first_win', // common
      'wc2026_participant', // seasonal
      'tipster_verified', // epic tipster
      'nation_morocco', // nation (real flag inlined)
      'referrer_century', // legendary social
    ];

    Widget row(bool locked) => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final c in codes)
              RivalaBadge.fromCode(c, size: 64, locked: locked),
          ],
        );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF050E12),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    row(false), // earned
                    const SizedBox(height: 24),
                    row(true), // locked
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // flutter_svg decodes asynchronously — pump past the placeholder.
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await expectLater(
      find.byType(Column).first,
      matchesGoldenFile('goldens/badges_v2.png'),
    );
  });
}

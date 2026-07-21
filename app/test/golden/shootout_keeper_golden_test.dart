import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/missions/presentation/widgets/shootout_painters.dart';

import '../helpers/load_fonts.dart';

void main() {
  setUpAll(loadRivalaFonts);

  // S117 — Claude Design `assets/game/keeper.svg` + Rivala floodlight
  // (teal halo + teal rim light) so the dark shorts/boots survive #050E12.
  // Windows-only golden (Skia AA per-platform).
  testWidgets('ShootoutGoalkeeper silhouette', skip: !Platform.isWindows,
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF0A151A),
          body: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Native size (as rendered in the shootout goal).
                const ShootoutGoalkeeper(),
                const SizedBox(width: 80),
                // 3x zoom for visual inspection of the silhouette.
                Transform.scale(
                  scale: 3,
                  child: const ShootoutGoalkeeper(),
                ),
                const SizedBox(width: 80),
              ],
            ),
          ),
        ),
      ),
    );
    // SvgPicture.asset resolves the bundle asynchronously: bounded pumps
    // (never pumpAndSettle — the halo/rim are static but the doctrine is
    // bounded pumps) so the golden captures the decoded vector, not the
    // one-frame placeholder.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 32));
    }
    await expectLater(
      find.byType(Row).first,
      matchesGoldenFile('goldens/shootout_keeper.png'),
    );
  });
}

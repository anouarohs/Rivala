import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/missions/presentation/widgets/shootout_painters.dart';

import '../helpers/load_fonts.dart';

void main() {
  setUpAll(loadRivalaFonts);

  // S106 — abstract monochrome keeper silhouette (no skin/hair/glove blobs).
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
    await expectLater(
      find.byType(Row).first,
      matchesGoldenFile('goldens/shootout_keeper.png'),
    );
  });
}

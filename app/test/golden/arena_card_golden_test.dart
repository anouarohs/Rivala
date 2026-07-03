import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/core/theme/app_theme.dart';

void main() {
  // Baseline PNG generated on Windows (the dev machine). Skia anti-
  // aliasing differs per platform, so the pixel comparison only runs
  // where the baseline was produced; CI (Ubuntu) skips.
  testWidgets('ArenaCard default golden', skip: !Platform.isWindows,
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              height: 200,
              child: ArenaCard(
                enableEntryAnimation: false,
                child: const Center(child: Text('GOLDEN TEST')),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ArenaCard),
      matchesGoldenFile('goldens/arena_card_default.png'),
    );
  });
}

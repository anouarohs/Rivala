import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/app_theme.dart';
import 'package:rivala/shared/primitives/led_matrix_text.dart';

void main() {
  // Baseline PNG generated on Windows (the dev machine). Skia anti-
  // aliasing differs per platform, so the pixel comparison only runs
  // where the baseline was produced; CI (Ubuntu) skips.
  testWidgets('LedMatrixText stadium board golden',
      skip: !Platform.isWindows, (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                LedMatrixText('07:42:19',
                    color: AppColors.primary, dotSize: 4),
                SizedBox(height: 16),
                LedMatrixText("78'", color: AppColors.live, dotSize: 4),
                SizedBox(height: 16),
                LedMatrixText('+150', color: AppColors.goldBrand, dotSize: 4),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(Column).first,
      matchesGoldenFile('goldens/led_matrix_board.png'),
    );
  });

  testWidgets('LedMatrixText sizes to its glyphs and skips unknowns',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: LedMatrixText('12:34', color: Color(0xFF14E7B8)),
          ),
        ),
      ),
    );
    final size = tester.getSize(find.byType(LedMatrixText));
    expect(size.width, greaterThan(0));
    expect(size.height, greaterThan(0));

    // Unknown glyphs degrade to spacing — never throw.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: LedMatrixText('AB12', color: Color(0xFF14E7B8)),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}

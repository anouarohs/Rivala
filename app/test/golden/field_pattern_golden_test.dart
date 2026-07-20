import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/primitives/field_pattern_bg.dart';

import '../helpers/load_fonts.dart';

/// S116 Passe 2 — pins the background texture and the celebration rays.
///
/// The point of this golden is a judgement call that is easy to get wrong in
/// code review but obvious in an image: the weave must be *barely* there. At
/// too high an opacity it reads as a grid and flattens the surface — the
/// opposite of what it is for.
void main() {
  setUpAll(loadRivalaFonts);

  testWidgets('Field pattern + celebration rays', skip: !Platform.isWindows,
      (tester) async {
    tester.view.physicalSize = const Size(600, 340);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: AppColors.background,
          body: Row(
            children: [
              // Shipping default (.05) over a card surface.
              Expanded(
                child: ColoredBox(
                  color: AppColors.surface2,
                  child: const FieldPatternBg(),
                ),
              ),
              // Exaggerated, to prove the painter tiles and staggers.
              Expanded(
                child: ColoredBox(
                  color: AppColors.surface2,
                  child: const FieldPatternBg(opacity: 0.22, cell: 40),
                ),
              ),
              // Rays over the app background.
              Expanded(
                child: Center(
                  child: CelebrationRays(size: 180),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 40));

    await expectLater(
      find.byType(Row),
      matchesGoldenFile('goldens/field_pattern.png'),
    );
  });
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/onboarding/presentation/screens/onboarding_language_screen.dart';

import '../helpers/load_fonts.dart';
import '../helpers/pump_app.dart';

void main() {
  setUpAll(loadRivalaFonts);

  // S104 visual-refonte diagnostic — render a REAL assembled first-
  // impression screen at iPhone 14 size so we can look at composition,
  // spacing, hierarchy and depth (not isolated-widget goldens).
  // Windows-only (Skia AA per-platform), like the other goldens.
  testWidgets('onboarding language screen — full frame',
      skip: !Platform.isWindows, (tester) async {
    tester.view.physicalSize = const Size(1170, 2532); // iPhone 14 @3x
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpApp(tester, child: const OnboardingLanguageScreen());
    // Land the flutter_animate entrance (fadeIn 350ms + slideY). The
    // scaffold has no infinite ticker (static field pattern) so settle
    // is safe and gives an ACCURATE render, not an opacity-0 artifact.
    await tester.pumpAndSettle(const Duration(milliseconds: 32));

    await expectLater(
      find.byType(OnboardingLanguageScreen),
      matchesGoldenFile('goldens/screen_onboarding_language.png'),
    );
  });
}

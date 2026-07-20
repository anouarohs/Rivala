import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/identity/rivala_icons.dart';

import '../helpers/load_fonts.dart';

/// S116 Passe 1 — guards the coin/wordmark coherence fix.
///
/// The founder asked repeatedly for the coin and the main logo to be
/// coherent. They were not: `wordmark_v18.png` sets RIVALA in a slanted
/// bevelled letterform while the coin's R stood upright — the same letter
/// drawn two different ways.
///
/// Claude Design V2 proposed replacing both with an abstract two-triangle
/// "clash" mark. Rendered through flutter_svg at real usage sizes it read
/// as a bowtie, collapsed below 24 px, and evoked neither football nor
/// Rivala — while its wordmark/lockup SVGs rendered with broken letterforms
/// (the `<text>` limitation flagged by the S114 audit). Rejected; those
/// assets are deliberately NOT bundled.
///
/// The coherence is therefore built on the founder's own validated
/// wordmark: the coin's R now carries the same italic slant. This golden
/// pins that slant across every size the app actually uses — the monogram
/// must stay centred and legible, especially in the small chip sizes where
/// a shear is most likely to push it off-axis.
void main() {
  setUpAll(loadRivalaFonts);

  testWidgets('R-Coin — italic monogram across usage sizes',
      skip: !Platform.isWindows, (tester) async {
    tester.view.physicalSize = const Size(560, 240);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const sizes = <double>[96, 64, 48, 32, 24, 20];

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFF050E12),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  for (final s in sizes) RivalaIcons.coin(size: s),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 60));

    await expectLater(
      find.byType(Wrap),
      matchesGoldenFile('goldens/coin_italic_r.png'),
    );
  });
}

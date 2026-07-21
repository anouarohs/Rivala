import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/identity/rivala_icons.dart';
import 'package:rivala/shared/identity/rivala_logo.dart';

import '../helpers/load_fonts.dart';

/// S117 — the Claude Design brand set, as actually rendered by the app.
///
/// The founder judged the design deliverable clearly better than the
/// hand-built coin and logo, and it is his brand: `RivalaIcons.coin`,
/// `RivalaLogo`, `RivalaMark` and `RivalaLockup` now all serve the design
/// assets. This golden proves they render correctly at every size the app
/// uses — the small coin especially, where a detailed rim turns to mud.
void main() {
  setUpAll(loadRivalaFonts);

  testWidgets('Brand set — coin + wordmark + mark + lockup',
      skip: !Platform.isWindows, (tester) async {
    tester.view.physicalSize = const Size(620, 470);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFF050E12),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Coin at real usage sizes (FAB → chip).
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    for (final s in <double>[96, 64, 48, 32, 24, 20])
                      RivalaIcons.coin(size: s),
                  ],
                ),
                const SizedBox(height: 28),
                // Wordmark at splash and app-bar sizes.
                const RivalaLogo(size: 44),
                const SizedBox(height: 16),
                const RivalaLogo(size: 24),
                const SizedBox(height: 24),
                // Mark + mono + lockup.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: const [
                    RivalaMark(size: 56),
                    SizedBox(width: 16),
                    RivalaMark(size: 32),
                    SizedBox(width: 16),
                    RivalaMark(size: 20, mono: true),
                    SizedBox(width: 24),
                    RivalaLockup(height: 34),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // flutter_svg decodes asynchronously — pump past the placeholder.
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));

    await expectLater(
      find.byType(Column).first,
      matchesGoldenFile('goldens/brand_set.png'),
    );
  });
}

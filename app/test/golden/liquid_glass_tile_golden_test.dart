import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/primitives/liquid_glass_tile.dart';

import '../helpers/load_fonts.dart';

void main() {
  setUpAll(loadRivalaFonts);

  // S112 — the v11 match-center stat grid rebuilt with LiquidGlassTile.
  testWidgets('LiquidGlassTile stat grid', skip: !Platform.isWindows,
      (tester) async {
    Widget stat(String label, String value, {Color? glow}) => LiquidGlassTile(
          glow: glow,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: BrandTypography.mono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedForeground,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: BrandTypography.speed(fontSize: 24, color: Colors.white),
              ),
            ],
          ),
        );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DecoratedBox(
            // Painted stadium wash so the glass has texture to refract.
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.7),
                radius: 1.2,
                colors: [Color(0xFF123642), Color(0xFF050E12)],
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: 360,
                  child: GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.7,
                    children: [
                      stat('POSSESSION', '54% · 46%'),
                      stat('TIRS', '12 · 9'),
                      stat('CORNERS', '7 · 5'),
                      stat('xG', '1.67 · 1.22'),
                      stat('FAUTES', '9 · 11', glow: AppColors.warning),
                      stat('CARTONS', '2 · 3', glow: AppColors.loss),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(GridView),
      matchesGoldenFile('goldens/liquid_glass_tile.png'),
    );
  });
}

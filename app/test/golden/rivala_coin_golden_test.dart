import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/identity/rivala_icons.dart';

void main() {
  // S105 — premium R-coin mint (rebuilt to hero-r-coin.png reference).
  // Windows-only golden (Skia AA per-platform).
  testWidgets('RivalaIcons.coin premium mint', skip: !Platform.isWindows,
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          backgroundColor: Color(0xFF0A0A0A),
          body: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Coin(180),
                SizedBox(width: 40),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Coin(64),
                    SizedBox(height: 20),
                    _Coin(38),
                    SizedBox(height: 20),
                    RivalaCoinFab(isLive: false),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(Row).first,
      matchesGoldenFile('goldens/rivala_coin_mint.png'),
    );
  });
}

class _Coin extends StatelessWidget {
  const _Coin(this.size);
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.goldBrand.withValues(alpha: 0.25),
              blurRadius: size * 0.3,
              spreadRadius: -size * 0.05,
            ),
          ],
        ),
        child: RivalaIcons.coin(size: size),
      );
}

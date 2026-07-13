import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/identity/rivala_logo.dart';

import '../helpers/load_fonts.dart';

void main() {
  setUpAll(loadRivalaFonts);

  // S112 — brand mark v2 (wordmark + integrated football + speed slash).
  testWidgets('RivalaLogo v2 mark', skip: !Platform.isWindows, (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          backgroundColor: Color(0xFF070E14),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RivalaLogo(size: 64, showTagline: true),
                SizedBox(height: 48),
                RivalaLogo(size: 40),
                SizedBox(height: 32),
                RivalaLogo(size: 22),
                SizedBox(height: 32),
                RivalaLogo(size: 40, accent: false),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(Column).first,
      matchesGoldenFile('goldens/rivala_logo_v2.png'),
    );
  });
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/core/theme/app_theme.dart';

void main() {
  // Baseline PNG generated on Windows (the dev machine). Skia anti-
  // aliasing differs per platform, so the pixel comparison only runs
  // where the baseline was produced; CI (Ubuntu) skips.
  testWidgets('RivalaAvatar placeholder golden', skip: !Platform.isWindows,
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const Scaffold(
          body: Center(
            child: RivalaAvatar(size: 64),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(RivalaAvatar),
      matchesGoldenFile('goldens/rivala_avatar_placeholder.png'),
    );
  });
}

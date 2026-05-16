import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/core/theme/app_theme.dart';

void main() {
  testWidgets('RivalaAvatar placeholder golden', (tester) async {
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

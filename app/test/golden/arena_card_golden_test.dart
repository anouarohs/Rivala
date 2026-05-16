import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/core/theme/app_theme.dart';

void main() {
  testWidgets('ArenaCard default golden', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              height: 200,
              child: ArenaCard(
                enableEntryAnimation: false,
                child: const Center(child: Text('GOLDEN TEST')),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ArenaCard),
      matchesGoldenFile('goldens/arena_card_default.png'),
    );
  });
}

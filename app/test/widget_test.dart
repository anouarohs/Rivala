import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';

void main() {
  testWidgets('Rivala logo renders brand wordmark and tagline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: RivalaLogo(
              showTagline: true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('RIVALA'), findsOneWidget);
    expect(find.text('FOOTBALL · LIVE · RIVALS'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/error_state_widget.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('default ErrorStateWidget renders title + subtitle + danger icon',
      (tester) async {
    await pumpApp(
      tester,
      child: const ErrorStateWidget(
        title: 'Something broke',
        subtitle: 'Try again later.',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Something broke'), findsOneWidget);
    expect(find.text('Try again later.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
  });

  testWidgets('ErrorStateWidget.network uses wifi_off icon', (tester) async {
    await pumpApp(
      tester,
      child: ErrorStateWidget.network(
        title: 'Offline',
        subtitle: 'Check your connection.',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
  });

  testWidgets('ErrorStateWidget.notFound uses search_off icon', (tester) async {
    await pumpApp(
      tester,
      child: ErrorStateWidget.notFound(
        title: 'Not found',
        subtitle: 'Item is gone.',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
  });

  testWidgets('ErrorStateWidget shows Retry CTA when handler provided',
      (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      child: ErrorStateWidget(
        title: 'Error',
        subtitle: 'Sub',
        ctaLabel: 'Retry',
        onCta: () => taps++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Retry'));
    expect(taps, 1);
  });
}

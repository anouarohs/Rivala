import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('EmptyStateWidget renders title + subtitle + icon',
      (tester) async {
    await pumpApp(
      tester,
      child: const EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: 'Nothing here',
        subtitle: 'Come back later.',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.text('Come back later.'), findsOneWidget);
    expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
  });

  testWidgets('EmptyStateWidget shows CTA when label + handler provided',
      (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      child: EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: 'Nothing',
        subtitle: 'Sub',
        ctaLabel: 'Retry',
        onCta: () => taps++,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(taps, 1);
  });

  testWidgets('EmptyStateWidget hides CTA when no handler', (tester) async {
    await pumpApp(
      tester,
      child: const EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: 'Nothing',
        subtitle: 'Sub',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ElevatedButton), findsNothing);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/identity/rivala_logo.dart';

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

    // S117 — the wordmark is now the Claude Design SVG asset, not Anton
    // text, so there is no Text('RIVALA') to find. It carries a semantics
    // label instead, which is what a screen reader (and this test) should
    // assert on — the brand must stay announced, whatever renders it.
    expect(
      find.bySemanticsLabel('Rivala'),
      findsOneWidget,
      reason: 'the wordmark must stay accessible after the asset swap',
    );
    // The tagline is localized ('app.tagline_caps' → "JOIN THE RIVALRY").
    // This bare harness has no EasyLocalization, so .tr() falls back to
    // the raw key; accept either so the test survives harness changes.
    // fr/en/ar parity of the key itself is enforced by verify_i18n.py.
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data == 'JOIN THE RIVALRY' || w.data == 'app.tagline_caps'),
      ),
      findsOneWidget,
    );
  });
}

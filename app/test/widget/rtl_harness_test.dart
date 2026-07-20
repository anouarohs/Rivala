import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

/// S116 — guards the test harness itself.
///
/// `pumpApp` used to pass an EMPTY `localizationsDelegates` list to strip
/// locale-picker noise. The side effect was invisible and total: without
/// `GlobalWidgetsLocalizations`, Flutter falls back to
/// `DefaultWidgetsLocalizations`, whose `textDirection` is **always** LTR.
/// Every widget test asking for `Locale('ar')` therefore rendered Arabic
/// left-to-right, and any future RTL assertion would have passed while
/// proving nothing.
///
/// Arabic is a target market for Rivala, not a courtesy translation. These
/// two tests are cheap insurance that the harness mirrors like production —
/// without them, the same "noise stripping" shortcut can silently return.
void main() {
  testWidgets('harness renders Arabic right-to-left', (tester) async {
    late TextDirection observed;

    await pumpApp(
      tester,
      locale: const Locale('ar'),
      child: Builder(
        builder: (context) {
          observed = Directionality.of(context);
          return const SizedBox.shrink();
        },
      ),
    );

    expect(
      observed,
      TextDirection.rtl,
      reason: 'Arabic must mirror — an LTR result means the localization '
          'delegates are missing again and every RTL test is void.',
    );
  });

  testWidgets('harness keeps English left-to-right', (tester) async {
    late TextDirection observed;

    await pumpApp(
      tester,
      child: Builder(
        builder: (context) {
          observed = Directionality.of(context);
          return const SizedBox.shrink();
        },
      ),
    );

    // The negative case matters: a harness hard-wired to RTL would pass the
    // test above for the wrong reason.
    expect(observed, TextDirection.ltr);
  });
}

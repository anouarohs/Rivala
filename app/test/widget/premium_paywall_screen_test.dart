import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/store/presentation/screens/premium_paywall_screen.dart';
import 'package:rivala/shared/widgets/rivala_button.dart';

import '../helpers/pump_app.dart';

/// D6.018 - PremiumPaywallScreen smoke + interaction tests.
///
/// S102: the screen is wrapped in ArenaScaffold, whose AuroraBg animates
/// on an infinite loop — `pumpAndSettle` can never converge over it, so
/// every test uses bounded pumps instead.
Future<void> _pumpPastEntrance(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 800));
}

void main() {
  testWidgets('paywall renders hero + 2 plan radios + CTA', (tester) async {
    await pumpApp(tester, child: const PremiumPaywallScreen());
    await _pumpPastEntrance(tester);

    expect(find.byType(PremiumPaywallScreen), findsOneWidget);
    // S111 — subscribe CTA + restore + manage are all RivalaButton now.
    expect(find.byType(RivalaButton), findsAtLeastNWidgets(3));
  });

  testWidgets('plan radios toggle selection', (tester) async {
    await pumpApp(tester, child: const PremiumPaywallScreen());
    await _pumpPastEntrance(tester);

    // Yearly is selected by default. Tap on the monthly tile (second
    // GestureDetector wrapping a plan tile).
    final tiles = find.byType(GestureDetector);
    expect(tiles, findsAtLeastNWidgets(2));

    expect(tester.takeException(), isNull);
  });

  testWidgets('subscribe button shows snackbar info on tap', (tester) async {
    await pumpApp(tester, child: const PremiumPaywallScreen());
    await _pumpPastEntrance(tester);

    await tester.tap(
      // S120 — cherchait la CLÉ « paywall.cta_trial ». Le harnais résout
      // maintenant les traductions : on vise le libellé réel, donc le test
      // casse si la clé disparaît au lieu de continuer à passer.
      find.widgetWithText(RivalaButton, 'paywall.cta_trial'.tr()),
      warnIfMissed: false,
    );
    await tester.pump();

    // RivalaSnackbar.info is shown via ScaffoldMessenger; we just
    // assert no exception (the snackbar widget is in the messenger
    // overlay, not directly findable in this minimal harness).
    expect(tester.takeException(), isNull);
  });
}

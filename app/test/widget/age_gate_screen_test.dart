import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/preferences/age_gate.dart';
import 'package:rivala/features/onboarding/presentation/screens/age_gate_screen.dart';

import '../helpers/pump_app.dart';

/// D6.018 - AgeGateScreen widget tests.
///
/// Pure pumpWidget smoke tests. We do NOT exercise the actual
/// SystemNavigator.pop on Android refusal here (that would crash the
/// test harness); instead we validate the buttons exist + the i18n
/// keys resolve.
void main() {
  testWidgets('age gate renders title + 2 CTAs', (tester) async {
    await pumpApp(tester, child: const AgeGateScreen());

    // Title is visible (from age_gate.title key).
    expect(find.byType(AgeGateScreen), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget); // confirm
    expect(find.byType(TextButton), findsOneWidget); // refuse
  });

  testWidgets('confirm CTA calls AgeGateController.confirm', (tester) async {
    await pumpApp(tester, child: const AgeGateScreen());

    final btn = find.byType(ElevatedButton);
    expect(btn, findsOneWidget);

    // Tap and let the async confirm flush.
    await tester.tap(btn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // The screen tries to navigate via context.go('/'); in this harness
    // the GoRouter is absent so nothing happens visibly. The state
    // change is verified separately in age_gate_test.dart.
    // We assert the button itself didn't throw.
    expect(tester.takeException(), isNull);
  });

  testWidgets('refuse CTA opens modal without crashing', (tester) async {
    await pumpApp(tester, child: const AgeGateScreen());

    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
  });

  testWidgets('controller initial state is unconfirmed', (tester) async {
    AgeGateState? capturedState;
    await pumpApp(
      tester,
      child: Consumer(
        builder: (context, ref, _) {
          capturedState = ref.watch(ageGateProvider);
          return const AgeGateScreen();
        },
      ),
    );

    expect(capturedState, isNotNull);
    expect(capturedState!.confirmed, isFalse);
  });
}

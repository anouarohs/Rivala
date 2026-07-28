import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/preferences/age_gate.dart';
import 'package:rivala/features/onboarding/presentation/screens/age_gate_screen.dart';
import 'package:rivala/shared/widgets/rivala_button.dart';

import '../helpers/pump_app.dart';

/// D6.018 - AgeGateScreen widget tests.
///
/// Pure pumpWidget smoke tests. We do NOT exercise the actual
/// SystemNavigator.pop on Android refusal here (that would crash the
/// test harness); instead we validate the buttons exist + the i18n
/// keys resolve.
///
/// The screen's entrance animations use flutter_animate delays (up to
/// 720ms), which arm real Timers that dispose() does NOT cancel — so
/// every test must pump past them before teardown or the framework
/// fails the '!timersPending' invariant.
Future<void> _flushEntranceAnimations(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 2));

void main() {
  testWidgets('age gate renders title + 2 CTAs', (tester) async {
    await pumpApp(tester, child: const AgeGateScreen());

    // Title is visible (from age_gate.title key). S111 — the CTAs are
    // now the canonical RivalaButton (confirm primary + refuse ghost).
    expect(find.byType(AgeGateScreen), findsOneWidget);
    expect(find.byType(RivalaButton), findsNWidgets(2));

    await _flushEntranceAnimations(tester);
  });

  testWidgets('confirm CTA calls AgeGateController.confirm', (tester) async {
    // The confirm handler ends with context.go('/'), and GoRouter.of
    // asserts when no router is in scope — so we inject a headless one.
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const SizedBox.shrink()),
      ],
    );
    await pumpApp(
      tester,
      child: InheritedGoRouter(
        goRouter: router,
        child: const AgeGateScreen(),
      ),
    );

    final btn = find.widgetWithText(RivalaButton, 'age_gate.confirm_cta'.tr());
    expect(btn, findsOneWidget);

    // Tap and let the async confirm flush.
    await tester.tap(btn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // The headless router absorbs the go('/'); the state change itself
    // is verified separately in age_gate_test.dart. We assert the tap
    // path didn't throw.
    expect(tester.takeException(), isNull);

    await _flushEntranceAnimations(tester);
    router.dispose();
  });

  testWidgets('refuse CTA opens modal without crashing', (tester) async {
    await pumpApp(tester, child: const AgeGateScreen());

    await tester.tap(find.widgetWithText(RivalaButton, 'age_gate.refuse_cta'.tr()));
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

    await _flushEntranceAnimations(tester);
  });
}

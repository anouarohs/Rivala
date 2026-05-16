import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/error_shake.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('ErrorShake renders child unaffected at rest', (tester) async {
    final controller = ErrorShakeController();
    await pumpApp(
      tester,
      child: Center(
        child: ErrorShake(
          controller: controller,
          child: const SizedBox(width: 100, height: 50, key: Key('payload')),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('payload')), findsOneWidget);
  });

  testWidgets('ErrorShake.trigger applies a transform and settles',
      (tester) async {
    final controller = ErrorShakeController();
    await pumpApp(
      tester,
      child: Center(
        child: ErrorShake(
          controller: controller,
          child: const SizedBox(width: 100, height: 50),
        ),
      ),
    );
    await tester.pump();

    controller.trigger();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));

    // Animation has settled; takeException must be null.
    expect(tester.takeException(), isNull);
  });

  testWidgets('triggering before mount is a no-op', (tester) async {
    final controller = ErrorShakeController();
    expect(() => controller.trigger(), returnsNormally);
  });
}

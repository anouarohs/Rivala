import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/animated_check.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('AnimatedCheck renders within fixed size', (tester) async {
    await pumpApp(
      tester,
      child: const Center(child: AnimatedCheck(size: 64)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final box = tester.getSize(find.byType(AnimatedCheck));
    expect(box, const Size(64, 64));
  });

  testWidgets('AnimatedCheck completes its draw without exception',
      (tester) async {
    await pumpApp(tester, child: const Center(child: AnimatedCheck()));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });
}

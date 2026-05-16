import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/min_touch_target.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('MinTouchTarget enforces 44x44 hit area', (tester) async {
    await pumpApp(
      tester,
      child: Center(
        child: MinTouchTarget(
          onTap: () {},
          child: const Icon(Icons.close, size: 14),
        ),
      ),
    );
    await tester.pump();

    final size = tester.getSize(find.byType(MinTouchTarget));
    expect(size, const Size(44, 44));
  });

  testWidgets('tap fires onTap', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      child: Center(
        child: MinTouchTarget(
          onTap: () => taps++,
          child: const Icon(Icons.close, size: 14),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(MinTouchTarget));
    expect(taps, 1);
  });

  testWidgets('custom minSize honored', (tester) async {
    await pumpApp(
      tester,
      child: Center(
        child: MinTouchTarget(
          minSize: 56,
          onTap: () {},
          child: const Icon(Icons.close, size: 14),
        ),
      ),
    );
    await tester.pump();

    final size = tester.getSize(find.byType(MinTouchTarget));
    expect(size, const Size(56, 56));
  });
}

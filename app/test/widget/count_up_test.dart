import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/count_up.dart';

import '../helpers/pump_app.dart';

void main() {
  group('CountUp', () {
    testWidgets('renders initial value immediately on first frame',
        (tester) async {
      await pumpApp(tester, child: const Center(child: CountUp(value: 42)));
      // The tween starts at end on first build (previousValue == value).
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('animates from previous to new value when widget updates',
        (tester) async {
      final key = UniqueKey();
      var current = 0;
      late StateSetter setOuterState;

      await pumpApp(
        tester,
        child: StatefulBuilder(
          builder: (context, setState) {
            setOuterState = setState;
            return Center(child: CountUp(key: key, value: current));
          },
        ),
      );

      // Initial frame: 0.
      expect(find.text('0'), findsOneWidget);

      // Bump value -> tween should land on 100 within the 600ms default.
      setOuterState(() => current = 100);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('100'), findsOneWidget);
    });

    testWidgets('uses the formatter when provided', (tester) async {
      await pumpApp(
        tester,
        child: Center(
          child: CountUp(
            value: 1500,
            formatter: (v) => 'x${v.toString().padLeft(5, '0')}x',
          ),
        ),
      );
      expect(find.text('x01500x'), findsOneWidget);
    });

    testWidgets('respects textAlign passthrough', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 200,
          child: CountUp(value: 7, textAlign: TextAlign.right),
        ),
      );
      final textWidget = tester.widget<Text>(find.text('7'));
      expect(textWidget.textAlign, TextAlign.right);
    });
  });
}

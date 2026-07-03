import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

import '../helpers/pump_app.dart';

/// The Animate wrapper arms a zero-delay Timer that a plain `pump()`
/// doesn't fire; pump a real duration before teardown or the framework
/// fails the '!timersPending' invariant.
Future<void> _flushAnimateTimer(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 100));

void main() {
  group('ShimmerCard', () {
    // NOTE: the harness mounts `home:` under tight full-screen constraints,
    // so size assertions need a Center to loosen them. `margin` is zeroed
    // because Container's margin inflates the widget's own render box.
    testWidgets('renders with default 80h × infinity width', (tester) async {
      await pumpApp(
        tester,
        child: const Center(
          child: SizedBox(
            width: 300,
            child: ShimmerCard(margin: EdgeInsets.zero),
          ),
        ),
      );
      final size = tester.getSize(find.byType(ShimmerCard));
      expect(size.width, 300);
      expect(size.height, 80);
      await _flushAnimateTimer(tester);
    });

    testWidgets('respects custom height + width', (tester) async {
      await pumpApp(
        tester,
        child: const Center(
          child: ShimmerCard(height: 220, width: 320, margin: EdgeInsets.zero),
        ),
      );
      final size = tester.getSize(find.byType(ShimmerCard));
      expect(size.width, 320);
      expect(size.height, 220);
      await _flushAnimateTimer(tester);
    });

    testWidgets('uses RepaintBoundary to isolate the animation layer',
        (tester) async {
      // Cheap perf guard: the shimmer effect repaints every frame, so we
      // wrap it in a RepaintBoundary so its repaints don't invalidate
      // surrounding card content. Tests that boundary stays in place.
      await pumpApp(
        tester,
        child: const SizedBox(width: 200, child: ShimmerCard()),
      );
      final repaintBoundaries = find.descendant(
        of: find.byType(ShimmerCard),
        matching: find.byType(RepaintBoundary),
      );
      expect(repaintBoundaries, findsAtLeastNWidgets(1));
      await _flushAnimateTimer(tester);
    });
  });
}

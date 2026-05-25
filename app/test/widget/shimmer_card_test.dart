import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

import '../helpers/pump_app.dart';

void main() {
  group('ShimmerCard', () {
    testWidgets('renders with default 80h × infinity width', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(width: 300, child: ShimmerCard()),
      );
      final size = tester.getSize(find.byType(ShimmerCard));
      expect(size.width, 300);
      expect(size.height, 80);
    });

    testWidgets('respects custom height + width', (tester) async {
      await pumpApp(
        tester,
        child: const ShimmerCard(height: 220, width: 320),
      );
      final size = tester.getSize(find.byType(ShimmerCard));
      expect(size.width, 320);
      expect(size.height, 220);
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
    });
  });
}

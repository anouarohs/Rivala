import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

import '../helpers/pump_app.dart';

void main() {
  group('ArenaCard', () {
    testWidgets('subtle level uses 16px radius', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 200,
          height: 100,
          child: ArenaCard(
            level: ArenaCardLevel.subtle,
            enableEntryAnimation: false,
            child: SizedBox.shrink(),
          ),
        ),
      );
      final clip = tester.widget<ClipRRect>(
        find.descendant(
          of: find.byType(ArenaCard),
          matching: find.byType(ClipRRect),
        ),
      );
      expect(
        clip.borderRadius,
        BorderRadius.circular(16),
      );
    });

    testWidgets('standard level uses 20px radius', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 200,
          height: 100,
          child: ArenaCard(
            enableEntryAnimation: false,
            child: SizedBox.shrink(),
          ),
        ),
      );
      final clip = tester.widget<ClipRRect>(
        find.descendant(
          of: find.byType(ArenaCard),
          matching: find.byType(ClipRRect),
        ),
      );
      expect(clip.borderRadius, BorderRadius.circular(20));
    });

    testWidgets('heavy level uses 24px radius', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 200,
          height: 100,
          child: ArenaCard(
            level: ArenaCardLevel.heavy,
            enableEntryAnimation: false,
            child: SizedBox.shrink(),
          ),
        ),
      );
      final clip = tester.widget<ClipRRect>(
        find.descendant(
          of: find.byType(ArenaCard),
          matching: find.byType(ClipRRect),
        ),
      );
      expect(clip.borderRadius, BorderRadius.circular(24));
    });

    testWidgets('custom borderRadius wins over level default', (tester) async {
      await pumpApp(
        tester,
        // Default level is standard; we omit it to keep the analyzer
        // happy. The point of this test is the borderRadius override.
        child: const SizedBox(
          width: 200,
          height: 100,
          child: ArenaCard(
            borderRadius: 8,
            enableEntryAnimation: false,
            child: SizedBox.shrink(),
          ),
        ),
      );
      final clip = tester.widget<ClipRRect>(
        find.descendant(
          of: find.byType(ArenaCard),
          matching: find.byType(ClipRRect),
        ),
      );
      expect(clip.borderRadius, BorderRadius.circular(8));
    });

    testWidgets('renders child', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 200,
          height: 100,
          child: ArenaCard(
            enableEntryAnimation: false,
            child: Text('PAYLOAD'),
          ),
        ),
      );
      expect(find.text('PAYLOAD'), findsOneWidget);
    });

    testWidgets('wraps in GestureDetector when onTap provided',
        (tester) async {
      var tapped = false;
      await pumpApp(
        tester,
        child: SizedBox(
          width: 200,
          height: 100,
          child: ArenaCard(
            enableEntryAnimation: false,
            onTap: () => tapped = true,
            child: const Text('TAP_ME'),
          ),
        ),
      );

      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('omits GestureDetector when onTap is null', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 200,
          height: 100,
          child: ArenaCard(
            enableEntryAnimation: false,
            child: SizedBox.shrink(),
          ),
        ),
      );
      // No GestureDetector should be wrapping the ArenaCard's root.
      final gestureDetectors = find.descendant(
        of: find.byType(ArenaCard),
        matching: find.byType(GestureDetector),
      );
      expect(gestureDetectors, findsNothing);
    });
  });
}

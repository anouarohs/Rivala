import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

import '../helpers/pump_app.dart';

/// A button that triggers a snackbar variant on tap. Lets us reach a
/// ScaffoldMessenger context via the tester without rolling our own
/// MaterialApp + Scaffold inside every test.
class _TriggerButton extends StatelessWidget {
  const _TriggerButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: onPressed,
          child: const Text('FIRE'),
        ),
      ),
    );
  }
}

void main() {
  group('RivalaSnackbar', () {
    testWidgets('success shows check_circle icon + message', (tester) async {
      late BuildContext capturedContext;
      await pumpApp(
        tester,
        child: _TriggerButton(
          onPressed: () {},
        ),
      );

      // Tap a no-op button just to ensure the tree is mounted; we'll
      // call show via a fresh tap-handler below.
      await tester.tap(find.text('FIRE'));
      await tester.pump();

      // Re-render with a real handler that captures context + fires
      // the success snackbar.
      await pumpApp(
        tester,
        child: Builder(
          builder: (ctx) {
            capturedContext = ctx;
            return _TriggerButton(
              onPressed: () =>
                  RivalaSnackbar.success(capturedContext, 'Pick locked'),
            );
          },
        ),
      );
      await tester.tap(find.text('FIRE'));
      await tester.pump(); // build snackbar
      await tester.pump(const Duration(milliseconds: 100)); // animate in

      expect(find.text('Pick locked'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
    });

    testWidgets('error shows error icon + message + optional detail',
        (tester) async {
      await pumpApp(
        tester,
        child: Builder(
          builder: (ctx) => _TriggerButton(
            onPressed: () => RivalaSnackbar.error(
              ctx,
              'Network down',
              detail: 'retry in 5s',
            ),
          ),
        ),
      );
      await tester.tap(find.text('FIRE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Network down'), findsOneWidget);
      expect(find.text('retry in 5s'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets('warning shows amber warning icon', (tester) async {
      await pumpApp(
        tester,
        child: Builder(
          builder: (ctx) => _TriggerButton(
            onPressed: () => RivalaSnackbar.warning(ctx, 'Low balance'),
          ),
        ),
      );
      await tester.tap(find.text('FIRE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Low balance'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('info shows info_outline icon', (tester) async {
      await pumpApp(
        tester,
        child: Builder(
          builder: (ctx) => _TriggerButton(
            onPressed: () => RivalaSnackbar.info(ctx, 'Available next update'),
          ),
        ),
      );
      await tester.tap(find.text('FIRE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Available next update'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
    });

    testWidgets('show with no icon renders message without leading icon',
        (tester) async {
      await pumpApp(
        tester,
        child: Builder(
          builder: (ctx) => _TriggerButton(
            onPressed: () => RivalaSnackbar.show(ctx, message: 'Bare message'),
          ),
        ),
      );
      await tester.tap(find.text('FIRE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Bare message'), findsOneWidget);
      // None of the 4 semantic icons should be present.
      expect(find.byIcon(Icons.check_circle_outline_rounded), findsNothing);
      expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
      expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
    });
  });
}

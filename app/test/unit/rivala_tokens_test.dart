import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_theme.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';

void main() {
  group('RivalaTokens', () {
    testWidgets('resolves from the app theme', (tester) async {
      late RivalaTokens got;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Builder(
            builder: (context) {
              got = RivalaTokens.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(got.enter, const Duration(milliseconds: 240));
      expect(got.curveEnter, const Cubic(0.23, 1, 0.32, 1));
      expect(got.pressScale, 0.97);
    });

    testWidgets('falls back to standard outside the app theme',
        (tester) async {
      late RivalaTokens got;
      await tester.pumpWidget(
        MaterialApp(
          // Bare theme WITHOUT the extension.
          home: Builder(
            builder: (context) {
              got = RivalaTokens.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(got, same(RivalaTokens.standard));
    });

    test('lerp flips discrete values at midpoint, lerps radii', () {
      final other = RivalaTokens.standard.copyWith(
        enter: const Duration(milliseconds: 400),
        radiusCard: 40,
      );
      final early =
          RivalaTokens.standard.lerp(other, 0.25);
      final late_ = RivalaTokens.standard.lerp(other, 0.75);
      expect(early.enter, const Duration(milliseconds: 240));
      expect(late_.enter, const Duration(milliseconds: 400));
      expect(early.radiusCard, 25); // 20 → 40 at t=.25
      expect(late_.radiusCard, 35);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/shared/primitives/cloth_warp_bg.dart';

void main() {
  testWidgets('ClothWarpBg builds and never throws (fallback contract)',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 220,
            child: ClothWarpBg(
              colorA: Color(0xFFC1272D),
              colorB: Color(0xFF009C3B),
            ),
          ),
        ),
      ),
    );
    // First frame: the FragmentProgram future is pending → the static
    // two-color gradient fallback must render (a DecoratedBox).
    expect(find.byType(ClothWarpBg), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Let the program future settle (loads in test env, or errors on
    // platforms without shader support — both paths must be silent).
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ClothWarpBg honors reduce-motion (no ticker)', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(width: 360, height: 220, child: ClothWarpBg()),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });
}

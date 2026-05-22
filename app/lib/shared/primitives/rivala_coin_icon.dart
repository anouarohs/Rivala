// v18 D2.004 — RivalaCoinIcon, the gold R-coin glyph.
//
// CustomPainter version of the v13 `CoinIcon` SVG. Renders:
//   1. Outer rim (deep gold #5C3F0A, 0.5px stroke)
//   2. Body radial gradient (#FFE36A → #F5C518 → #A0801A) from 35/35 origin
//   3. Inner subtle ring (rgba black 0.18) for depth
//   4. Embossed "R" in Anton, deep gold #5C3F0A
//
// Used wherever we display coin amounts (balance chip, transactions,
// rewards, store packs). Replaces the previous Icons.bolt_rounded which
// was thematically off (electricity vs currency).

import 'package:flutter/material.dart';

class RivalaCoinIcon extends StatelessWidget {
  const RivalaCoinIcon({
    super.key,
    this.size = 18,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Semantics(
        label: 'R-coin',
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _CoinPainter(),
            child: Center(
              child: Text(
                'R',
                style: TextStyle(
                  fontFamily: 'Anton',
                  fontWeight: FontWeight.w400,
                  fontSize: size * 0.62,
                  color: const Color(0xFF5C3F0A),
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CoinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final center = Offset(radius, radius);

    // Body radial gradient.
    final bodyRect = Rect.fromCircle(
      center: Offset(size.width * 0.35, size.height * 0.35),
      radius: radius * 1.6,
    );
    final body = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0xFFFFE36A),
          Color(0xFFF5C518),
          Color(0xFFA0801A),
        ],
        stops: [0, 0.6, 1],
      ).createShader(bodyRect);
    canvas.drawCircle(center, radius - 0.5, body);

    // Outer rim.
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = const Color(0xFF5C3F0A);
    canvas.drawCircle(center, radius - 0.25, rim);

    // Inner ring (subtle dark line for depth).
    final innerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = Colors.black.withValues(alpha: 0.18);
    canvas.drawCircle(center, radius - 2, innerRing);
  }

  @override
  bool shouldRepaint(_CoinPainter old) => false;
}

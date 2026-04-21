import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A subtle custom painter that draws a football pitch or hexagonal grid pattern.
/// Used to add 'Football DNA' to minimalist dark backgrounds.
class FootballFieldPattern extends StatelessWidget {
  const FootballFieldPattern({
    super.key,
    this.opacity = 0.03,
    this.color = Colors.teal,
  });

  final double opacity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FieldPainter(opacity, color),
      child: Container(),
    );
  }
}

class _FieldPainter extends CustomPainter {
  _FieldPainter(this.opacity, this.lineColor);
  final double opacity;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw Hexagonal Grid
    const hexRadius = 60.0;
    final hexHeight = math.sqrt(3) * hexRadius;
    final hexWidth = 2 * hexRadius;

    for (double y = 0; y < size.height + hexHeight; y += hexHeight * 0.75) {
      final isOdd = (y / (hexHeight * 0.75)).round() % 2 == 1;
      final xOffset = isOdd ? hexWidth * 0.75 : 0.0;

      for (double x = -xOffset; x < size.width + hexWidth; x += hexWidth * 1.5) {
        _drawHexagon(canvas, Offset(x, y), hexRadius, paint);
      }
    }

    // Draw subtle pitch lines (center circle and midline)
    final pitchPaint = Paint()
      ..color = lineColor.withValues(alpha: opacity * 1.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width, size.height * 0.5),
      pitchPaint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      80,
      pitchPaint,
    );
  }

  void _drawHexagon(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60) * math.pi / 180;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


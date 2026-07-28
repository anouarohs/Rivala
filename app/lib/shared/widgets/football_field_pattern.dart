import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// A subtle custom painter that draws a football pitch or hexagonal grid pattern.
/// Used to add 'Football DNA' to minimalist dark backgrounds.
class FootballFieldPattern extends StatelessWidget {
  const FootballFieldPattern({
    super.key,
    this.opacity = 0.03,
    this.color = AppColors.primary,
  });

  final double opacity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FieldPainter(opacity, color),
      child: const SizedBox.expand(),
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
      ..strokeWidth = 1;

    // Draw Hexagonal Grid
    const hexRadius = 60.0;
    final hexHeight = math.sqrt(3) * hexRadius;
    const hexWidth = 2 * hexRadius;

    for (double y = 0; y < size.height + hexHeight; y += hexHeight * 0.75) {
      final rowIndex = (y / (hexHeight * 0.75)).round();
      final isOdd = rowIndex.isOdd;
      final xOffset = isOdd ? hexWidth * 0.75 : 0.0;

      for (var x = -xOffset; x < size.width + hexWidth; x += hexWidth * 1.5) {
        _drawHexagon(canvas, Offset(x, y), hexRadius, paint);
      }
    }

    // Draw subtle pitch lines (center circle and midline)
    final pitchPaint = Paint()
      ..color = lineColor.withValues(alpha: opacity * 1.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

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
    for (var i = 0; i < 6; i++) {
      final angle = (i * 60) * math.pi / 180;
      if (i == 0) {
        path.moveTo(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
      } else {
        path.lineTo(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        );
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


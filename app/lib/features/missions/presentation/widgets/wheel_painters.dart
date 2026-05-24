import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// Wheel of fortune visual module — extracted from rival_wheel_screen.dart
/// in v18.0.20 (pure cut, no behavioural change).
///
/// Public surface (consumed by _RivalWheelScreenState):
///   - [RivalWheelPainter]  paints the 8-segment wheel
///   - [WheelPointerPainter] paints the descending pointer arrow
///
/// _Seg (data class) stays file-private.

class RivalWheelPainter extends CustomPainter {
  // Segment config: [label, bgColor, textColor]
  static const _segments = [
    _Seg('+50', AppColors.surface2, AppColors.primary),
    _Seg('+100', AppColors.surface2, AppColors.accent),
    _Seg('XP x2', AppColors.surface2, AppColors.neonPurple),
    _Seg('ENERGY', AppColors.surface2, AppColors.profit),
    _Seg('+250', AppColors.warning, AppColors.background),
    _Seg('MYSTERY', AppColors.surface1, AppColors.warning),
    _Seg('+500', AppColors.warning, AppColors.background),
    _Seg('JACKPOT', AppColors.primary, AppColors.background),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const segAngle = math.pi * 2 / 8;

    final paint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < 8; i++) {
      final startAngle = i * segAngle - (math.pi / 2) - (segAngle / 2);
      final seg = _segments[i];

      // Fill segment
      paint.color = seg.bg;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segAngle,
        true,
        paint,
      );

      // Border
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segAngle,
        true,
        borderPaint,
      );

      // Label
      _drawSegmentLabel(canvas, center, radius, i, seg);
    }

    // Outer gold rim (premium feel)
    final goldRimPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          AppColors.goldMid,
          AppColors.goldDeep,
          AppColors.goldBrand,
          AppColors.goldDeep,
          AppColors.goldMid,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, goldRimPaint);

    // Inner subtle ring
    final innerRingPaint = Paint()
      ..color = const Color(0x33FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, radius - 6, innerRingPaint);
  }

  void _drawSegmentLabel(
    Canvas canvas,
    Offset center,
    double radius,
    int index,
    _Seg seg,
  ) {
    const segAngle = math.pi * 2 / 8;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(index * segAngle);

    final tp = TextPainter(
      text: TextSpan(
        text: seg.label,
        style: BrandTypography.mono(
          color: seg.textColor,
          fontSize: seg.label.length > 4 ? 13 : 15,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(-tp.width / 2, -radius + 35));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Seg {
  const _Seg(this.label, this.bg, this.textColor);
  final String label;
  final Color bg;
  final Color textColor;
}

/// Gold triangle pointer at the top of the wheel.
class WheelPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();

    // Gold gradient fill
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.goldMid, AppColors.goldLo],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, paint);

    // Drop shadow
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0x66D4AF37)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

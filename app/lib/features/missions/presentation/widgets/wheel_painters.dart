import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/missions/presentation/widgets/wheel_segments.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// Wheel of fortune visual module — extracted from rival_wheel_screen.dart
/// in v18.0.20 (pure cut, no behavioural change).
///
/// Public surface (consumed by _RivalWheelScreenState):
///   - [RivalWheelPainter]  paints the server-declared wheel face
///   - [WheelPointerPainter] paints the descending pointer arrow
///
/// S114 — the segment list moved to [WheelSegment]/`wheelSegmentsProvider`:
/// the face is server-driven, so it can no longer drift from the payouts.

class RivalWheelPainter extends CustomPainter {
  /// S114 — the face is built from the server table (see [WheelSegment]).
  /// Nothing here assumes a segment COUNT any more: the geometry is derived
  /// from `segments.length`, which is what makes the old
  /// `segmentIndex * 45°` misalignment unrepresentable.
  RivalWheelPainter({required this.segments});

  final List<WheelSegment> segments;

  @override
  void paint(Canvas canvas, Size size) {
    if (segments.isEmpty) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final segAngle = math.pi * 2 / segments.length;

    final paint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < segments.length; i++) {
      final startAngle = i * segAngle - (math.pi / 2) - (segAngle / 2);
      final seg = segments[i];

      // Fill segment
      paint.color = seg.background;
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
      _drawSegmentLabel(canvas, center, radius, i, seg, segAngle);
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
    WheelSegment seg,
    double segAngle,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(index * segAngle);

    final label = seg.label;
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: BrandTypography.mono(
          color: seg.foreground,
          fontSize: label.length > 4 ? 13 : 15,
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
  bool shouldRepaint(covariant RivalWheelPainter oldDelegate) =>
      oldDelegate.segments != segments;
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

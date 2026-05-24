import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// Shootout mini-game visual module — extracted from shootout_screen.dart
/// in v18.0.17 (pure cut, no behavioural change).
///
/// Public surface (consumed by ShootoutScreen's State):
///   - [ShootoutStatChip]            stats label + value chip
///   - [ShootoutGoalFramePainter]    chrome goal posts + diagonal net
///   - [ShootoutPitchPerspectivePainter] vanishing-point pitch perspective
///   - [ShootoutGoalkeeper]          the keeper widget (wraps [_GoalkeeperPainter])
///
/// _GoalkeeperPainter stays file-private — only consumed by
/// [ShootoutGoalkeeper] inside this file.

/// Stat chip rendered in the shootout header (Tirs / Buts / Précision).
class ShootoutStatChip extends StatelessWidget {
  const ShootoutStatChip({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: BrandTypography.mono(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: BrandTypography.mono(
              fontSize: 10,
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Premium chrome goal posts + diagonal net pattern + inner glow.
class ShootoutGoalFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Goal posts — chrome gradient
    final postPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.foreground,
          AppColors.secondaryForeground,
          AppColors.foreground,
        ],
        stops: [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 3 posts (left vertical + top horizontal + right vertical)
    final goalPath = Path()
      ..moveTo(2, size.height)
      ..lineTo(2, 4)
      ..lineTo(size.width - 2, 4)
      ..lineTo(size.width - 2, size.height);
    canvas.drawPath(goalPath, postPaint);

    // Net pattern (diagonal hatching for depth)
    final netPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 0.6
      ..style = PaintingStyle.stroke;
    const spacing = 14.0;
    for (double x = 0; x < size.width + size.height; x += spacing) {
      canvas.drawLine(
          Offset(x, 0), Offset(x - size.height, size.height), netPaint);
    }
    for (double x = 0; x < size.width + size.height; x += spacing) {
      canvas.drawLine(
          Offset(x - size.height, 0), Offset(x, size.height), netPaint);
    }

    // Subtle inner glow
    final innerGlowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.06)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRect(
      Rect.fromLTWH(2, 4, size.width - 4, size.height - 6),
      innerGlowPaint,
    );

    // Top crossbar shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawLine(
      const Offset(4, 8),
      Offset(size.width - 4, 8),
      shadowPaint..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Stadium pitch perspective — vanishing-point converging lines +
/// penalty spot + subtle grass texture.
class ShootoutPitchPerspectivePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Penalty box converging lines (perspective vanishing point top-center)
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final vp = Offset(size.width / 2, size.height * 0.15);
    final blCorner = Offset(0, size.height);
    final brCorner = Offset(size.width, size.height);

    canvas.drawLine(blCorner, vp, linePaint);
    canvas.drawLine(brCorner, vp, linePaint);

    // Penalty spot (white circle on the ground)
    final spotPaint = Paint()..color = Colors.white.withValues(alpha: 0.4);
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.85),
      4,
      spotPaint,
    );

    // Grass texture (subtle horizontal lines)
    final grassPaint = Paint()
      ..color = AppColors.pitchGrass.withValues(alpha: 0.15)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;
    for (double y = size.height * 0.55; y < size.height; y += 6) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        grassPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Premium goalkeeper sprite — jersey + arms + head + shorts + gloves +
/// jersey number, rendered via the file-private [_GoalkeeperPainter].
class ShootoutGoalkeeper extends StatelessWidget {
  const ShootoutGoalkeeper({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 76,
      child: CustomPaint(painter: _GoalkeeperPainter()),
    );
  }
}

class _GoalkeeperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Body (jersey) — neon teal gradient
    final jerseyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.jerseyTealHi,
          AppColors.jerseyTealMid,
          AppColors.jerseyTealLo,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Body torso (rounded rect)
    final torsoPath = Path()
      ..addRRect(RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.18, h * 0.32, w * 0.64, h * 0.45),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
        bottomLeft: const Radius.circular(4),
        bottomRight: const Radius.circular(4),
      ));
    canvas.drawPath(torsoPath, jerseyPaint);

    // Arms (extended sideways for ready-to-dive pose)
    final armPaint = Paint()
      ..color = AppColors.jerseyTealMid
      ..strokeWidth = w * 0.18
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.18, h * 0.42),
      Offset(0, h * 0.55),
      armPaint,
    );
    canvas.drawLine(
      Offset(w * 0.82, h * 0.42),
      Offset(w, h * 0.55),
      armPaint,
    );

    // Head (skin tone)
    final headPaint = Paint()..color = AppColors.skinTone;
    canvas.drawCircle(Offset(w / 2, h * 0.18), w * 0.20, headPaint);

    // Hair (dark)
    final hairPaint = Paint()..color = AppColors.hairBlack;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w / 2, h * 0.18), radius: w * 0.20),
      3.14,
      3.14,
      true,
      hairPaint,
    );

    // Shorts + lower legs
    final shortsPaint = Paint()..color = AppColors.jetBlack;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.22, h * 0.74, w * 0.56, h * 0.10),
      shortsPaint,
    );

    final legPaint = Paint()
      ..color = AppColors.skinTone
      ..strokeWidth = w * 0.14
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.36, h * 0.84),
      Offset(w * 0.36, h * 0.96),
      legPaint,
    );
    canvas.drawLine(
      Offset(w * 0.64, h * 0.84),
      Offset(w * 0.64, h * 0.96),
      legPaint,
    );

    // Gloves (large, gold)
    final glovePaint = Paint()..color = AppColors.goldMid;
    canvas.drawCircle(Offset(0, h * 0.55), w * 0.15, glovePaint);
    canvas.drawCircle(Offset(w, h * 0.55), w * 0.15, glovePaint);

    // Jersey number "1" (centered on torso)
    final tp = TextPainter(
      text: const TextSpan(
        text: '1',
        style: TextStyle(
          color: AppColors.jetBlack,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          fontFamily: 'Anton',
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset((w - tp.width) / 2, h * 0.48));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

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
            // S106 speed rollout — live game KPI (Tirs/Buts/Précision).
            style: BrandTypography.speed(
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

/// Abstract keeper silhouette — monochrome teal, sticker-premium (S106).
/// No skin tone, no hair, no glove blobs: an iconic lit figure in a
/// ready-to-dive spread, rendered via the file-private [_GoalkeeperPainter].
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

    // Ambient halo — the keeper reads as a floodlit figure.
    canvas.drawCircle(
      Offset(w / 2, h * 0.42),
      w * 0.52,
      Paint()
        ..color = AppColors.jerseyTealMid.withValues(alpha: 0.18)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.28),
    );

    // ONE monochrome gradient for the whole silhouette (top-lit teal).
    final shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.jerseyTealHi,
        AppColors.jerseyTealMid,
        AppColors.jerseyTealLo,
      ],
    ).createShader(Rect.fromLTWH(0, 0, w, h));
    final body = Paint()..shader = shader;

    // Head + neck
    canvas.drawCircle(Offset(w / 2, h * 0.13), w * 0.16, body);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.44, h * 0.19, w * 0.12, h * 0.08),
      body,
    );

    // Torso
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.26, h * 0.26, w * 0.48, h * 0.34),
        Radius.circular(w * 0.10),
      ),
      body,
    );

    // Arms spread up-out — the dive-ready pose.
    final arm = Paint()
      ..shader = shader
      ..strokeWidth = w * 0.15
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(w * 0.30, h * 0.32),
      Offset(w * 0.04, h * 0.14),
      arm,
    );
    canvas.drawLine(
      Offset(w * 0.70, h * 0.32),
      Offset(w * 0.96, h * 0.14),
      arm,
    );

    // Legs slightly apart, planted.
    final leg = Paint()
      ..shader = shader
      ..strokeWidth = w * 0.14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(w * 0.42, h * 0.58),
      Offset(w * 0.33, h * 0.94),
      leg,
    );
    canvas.drawLine(
      Offset(w * 0.58, h * 0.58),
      Offset(w * 0.67, h * 0.94),
      leg,
    );

    // Jersey number "1" — white, the only second color.
    final tp = TextPainter(
      text: TextSpan(
        text: '1',
        style: TextStyle(
          color: Colors.white,
          fontSize: h * 0.22,
          fontWeight: FontWeight.w900,
          fontFamily: 'Anton',
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset((w - tp.width) / 2, h * 0.30));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

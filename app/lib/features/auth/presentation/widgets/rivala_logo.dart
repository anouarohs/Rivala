import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// Rivala brand logo — wordmark "RIVALA" with a football dot above the R.
/// Replaces the old double-R mirror concept entirely.
class RivalaLogo extends StatelessWidget {
  const RivalaLogo({
    super.key,
    this.size = 32,
    this.color,
    this.showTagline = false,
    // Legacy compat params — ignored
    this.isSmall = false,
  });

  final double size;
  final Color? color;
  final bool showTagline;
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    final logoColor = color ?? AppColors.primary;
    final ballSize = size * 0.22;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Text(
              'RIVALA',
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: size,
                fontWeight: FontWeight.w700,
                color: logoColor,
                letterSpacing: size * 0.04,
                height: 1,
              ),
            ),
            Positioned(
              top: -(ballSize * 1.1),
              left: size * 0.04,
              child: _FootballDot(size: ballSize, color: logoColor),
            ),
          ],
        ),
        if (showTagline) ...[
          const SizedBox(height: 6),
          Text(
            'FOOTBALL · LIVE · RIVALS',
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: size * 0.24,
              fontWeight: FontWeight.w600,
              color: logoColor.withValues(alpha: 0.55),
              letterSpacing: size * 0.06,
            ),
          ),
        ],
      ],
    );
  }
}

class _FootballDot extends StatelessWidget {
  const _FootballDot({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _FootballPainter(color: color)),
    );
  }
}

class _FootballPainter extends CustomPainter {
  const _FootballPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.85, fillPaint);

    final circlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.12;
    canvas.drawCircle(center, radius * 0.85, circlePaint);

    final patchPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.22, patchPaint);

    final patchRadius = radius * 0.10;
    final patchDist = radius * 0.52;
    for (var i = 0; i < 5; i++) {
      final angle = (i * 72 - 90) * math.pi / 180;
      final px = center.dx + patchDist * math.cos(angle);
      final py = center.dy + patchDist * math.sin(angle);
      canvas.drawCircle(Offset(px, py), patchRadius, patchPaint);
    }
  }

  @override
  bool shouldRepaint(_FootballPainter old) => old.color != color;
}


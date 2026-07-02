import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// v18.3.33 — TOKENOMICS_V1 §3 shared primitive: circular progress ring with
/// an optional breathing glow (BRAND canon: 2s reverse cycle). Used by the
/// POWER mining ring (MyClubCard) and the daily-mint escalator ring
/// (ArenaStreakBanner). Direction-neutral (12-o'clock start) → RTL-safe.
class RivalaProgressRing extends StatelessWidget {
  const RivalaProgressRing({
    required this.progress,
    this.size = 40,
    this.color = AppColors.primary,
    this.strokeWidth = 3,
    this.breathe = true,
    this.child,
    super.key,
  });

  /// 0.0 → 1.0 fill of the ring.
  final double progress;
  final double size;
  final Color color;
  final double strokeWidth;

  /// Breathing glow layer behind the ring (disable in dense lists).
  final bool breathe;

  /// Centered content (icon, counter…).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (breathe)
            Container(
              width: size - 6,
              height: size - 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.45),
                    blurRadius: 14,
                    spreadRadius: -2,
                  ),
                ],
              ),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .fade(begin: 0.35, end: 1.0, duration: 2000.ms),
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(
              progress: progress,
              color: color,
              strokeWidth: strokeWidth,
            ),
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });
  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = AppColors.surface3;
    canvas.drawCircle(center, radius, track);

    if (progress <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5707963267948966, // 12 o'clock
      6.283185307179586 * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}

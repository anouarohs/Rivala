import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_curves.dart';

/// D2.037 - Animated success checkmark (draw-on 400ms).
///
/// Use after a successful operation (pick lock, vote cast, purchase
/// confirmed) instead of a static check icon. The path draws progressively
/// with a [RivalaCurves.snap] curve giving the gesture a confident "done"
/// feel rather than a jump-in icon.
///
/// Pairs nicely with [AudioHapticService.pickLock] or `.streakExtend`.
///
/// ```dart
/// AnimatedCheck(size: 48)
/// ```
class AnimatedCheck extends StatefulWidget {
  const AnimatedCheck({
    this.size = 48,
    this.color = AppColors.profit,
    this.strokeWidth = 4,
    this.duration = const Duration(milliseconds: 400),
    super.key,
  });

  final double size;
  final Color color;
  final double strokeWidth;
  final Duration duration;

  @override
  State<AnimatedCheck> createState() => _AnimatedCheckState();
}

class _AnimatedCheckState extends State<AnimatedCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    duration: widget.duration,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) => CustomPaint(
          painter: _CheckPainter(
            progress: RivalaCurves.snap.transform(_ctrl.value),
            color: widget.color,
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // Two-segment check: short stem (0..0.4) then long arm (0.4..1.0).
    final p0 = Offset(size.width * 0.18, size.height * 0.52);
    final p1 = Offset(size.width * 0.42, size.height * 0.74);
    final p2 = Offset(size.width * 0.82, size.height * 0.30);

    final path = Path()..moveTo(p0.dx, p0.dy);
    if (progress <= 0.40) {
      final t = progress / 0.40;
      path.lineTo(
        p0.dx + (p1.dx - p0.dx) * t,
        p0.dy + (p1.dy - p0.dy) * t,
      );
    } else {
      path.lineTo(p1.dx, p1.dy);
      final t = (progress - 0.40) / 0.60;
      path.lineTo(
        p1.dx + (p2.dx - p1.dx) * t,
        p1.dy + (p2.dy - p1.dy) * t,
      );
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) =>
      old.progress != progress || old.color != color;
}

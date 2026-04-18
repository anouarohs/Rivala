import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// A premium, animated Goal Post icon for the central navigation button.
/// Features a glowing net and sharp neon poles.
class GoalPostIcon extends StatefulWidget {
  const GoalPostIcon({super.key, this.size = 48});
  final double size;

  @override
  State<GoalPostIcon> createState() => _GoalPostIconState();
}

class _GoalPostIconState extends State<GoalPostIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size * 0.8),
          painter: _GoalPostPainter(
            glowFactor: _controller.value,
            primaryColor: AppColors.primary,
            accentColor: AppColors.accent,
          ),
        );
      },
    );
  }
}

class _GoalPostPainter extends CustomPainter {
  _GoalPostPainter({
    required this.glowFactor,
    required this.primaryColor,
    required this.accentColor,
  });

  final double glowFactor;
  final Color primaryColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. NO rectangular glow (removed for 'epuré' feel)

    // 2. Draw the NET (Crystalline, very thin)
    final netPaint = Paint()
      ..color = Colors.white.withOpacity(0.08 + (0.04 * glowFactor))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.3;

    // Horizontal net lines
    final netRect = Rect.fromLTWH(w * 0.12, h * 0.15, w * 0.76, h * 0.85);
    for (double i = 1; i < 5; i++) {
        canvas.drawLine(
        Offset(netRect.left, h * (0.2 * i)),
        Offset(netRect.right, h * (0.2 * i)),
        netPaint,
        );
    }
    // Vertical net lines
    for (double i = 1; i < 6; i++) {
        canvas.drawLine(
        Offset(w * (0.15 * i + 0.05), h * 0.15),
        Offset(w * (0.15 * i + 0.05), h),
        netPaint,
        );
    }

    // 3. Draw the POLES (Brushed Titanium / Glass Rod look)
    // Multi-stop gradient for metallic reflection
    final polePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          primaryColor.withOpacity(0.8),
          Colors.white.withOpacity(0.9), // The "Spark" / Reflection
          accentColor.withOpacity(0.8),
        ],
        stops: const [0.35, 0.5, 0.65],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final polePath = Path()
      ..moveTo(w * 0.1, h)
      ..lineTo(w * 0.1, h * 0.1)
      ..lineTo(w * 0.9, h * 0.1)
      ..lineTo(w * 0.9, h);

    // Subtle ambient glow on poles ONLY (organic breath)
    canvas.drawPath(
      polePath,
      Paint()
        ..color = primaryColor.withOpacity(0.15 * glowFactor)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    canvas.drawPath(polePath, polePaint);
    
    // 4. Draw a tiny "light catcher" dot at the corner
    final sparkPaint = Paint()
      ..color = Colors.white.withOpacity(0.8 * glowFactor)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
    canvas.drawCircle(Offset(w * 0.1, h * 0.1), 1.0, sparkPaint);
  }

  @override
  bool shouldRepaint(covariant _GoalPostPainter oldDelegate) => 
      oldDelegate.glowFactor != glowFactor;
}

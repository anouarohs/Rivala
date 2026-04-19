import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';

class ArenaMapWidget extends StatefulWidget {
  const ArenaMapWidget({super.key});

  @override
  State<ArenaMapWidget> createState() => _ArenaMapWidgetState();
}

class _ArenaMapWidgetState extends State<ArenaMapWidget> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.3),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceHover.withOpacity(0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // 1. Dotted Technical Grid Background
          Positioned.fill(
            child: CustomPaint(
              painter: _ArenaMapPainter(pulseValue: _pulseController.value),
            ),
          ),

          // 2. HUD Overlays
          Positioned(
            top: 16,
            left: 16,
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
                const SizedBox(width: 8),
                Text(
                  'GLOBAL ARENA MONITORING'.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ],
            ),
          ),
          
          Positioned(
            bottom: 16,
            right: 16,
            child: Text(
              'SCANNING SECTOR 07...'.toUpperCase(),
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 7,
                fontWeight: FontWeight.w900,
                fontFamily: 'JetBrainsMono',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArenaMapPainter extends CustomPainter {
  final double pulseValue;
  _ArenaMapPainter({required this.pulseValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..style = PaintingStyle.fill;

    // Draw stylized dotted continents (Mock representation)
    const int rows = 18;
    const int cols = 36;
    final double cellW = size.width / cols;
    final double cellH = size.height / rows;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        // Simple shape logic for a "world map" look
        bool isLand = false;
        // North America
        if (r > 3 && r < 8 && c > 3 && c < 10) isLand = true;
        // South America
        if (r >= 8 && r < 14 && c > 6 && c < 10) isLand = true;
        // Europe / Africa
        if (r > 3 && r < 14 && c > 15 && c < 20) isLand = true;
        // Asia
        if (r > 3 && r < 10 && c > 20 && c < 30) isLand = true;
        // Australia
        if (r > 12 && r < 16 && c > 28 && c < 33) isLand = true;

        if (isLand) {
          canvas.drawCircle(
            Offset(c * cellW + cellW / 2, r * cellH + cellH / 2),
            1.2,
            paint,
          );
        }
      }
    }

    // Radar Pings (Hotspots)
    _drawPing(canvas, Offset(size.width * 0.48, size.height * 0.45)); // Algiers/MA region
    _drawPing(canvas, Offset(size.width * 0.49, size.height * 0.35)); // Paris region
    _drawPing(canvas, Offset(size.width * 0.55, size.height * 0.48)); // Riyadh region
  }

  void _drawPing(Canvas canvas, Offset pos) {
    final double pingRadius = 30 * pulseValue;
    final double opacity = (1.0 - pulseValue).clamp(0.0, 1.0);

    final pingPaint = Paint()
      ..color = AppColors.primary.withOpacity(opacity * 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(pos, pingRadius, pingPaint);
    canvas.drawCircle(pos, 2, Paint()..color = AppColors.primary.withOpacity(opacity));
  }

  @override
  bool shouldRepaint(covariant _ArenaMapPainter oldDelegate) => oldDelegate.pulseValue != pulseValue;
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/models/match_hotspot.dart';

class ArenaMapWidget extends StatefulWidget {
  const ArenaMapWidget({
    super.key,
    this.hotspots,
    this.onHotspotTap,
    this.height = 180,
  });

  final List<MatchHotspot>? hotspots;
  final ValueChanged<MatchHotspot>? onHotspotTap;
  final double height;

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
    return GestureDetector(
      onTapDown: (details) {
        if (widget.hotspots == null || widget.onHotspotTap == null) return;
        final RenderBox box = context.findRenderObject() as RenderBox;
        final localPos = box.globalToLocal(details.globalPosition);
        
        // Find if a hotspot was tapped (Rough proximity)
        for (final hs in widget.hotspots!) {
          final hsPos = Offset(hs.relativePosition.dx * box.size.width, hs.relativePosition.dy * box.size.height);
          if ((localPos - hsPos).distance < 20) {
            widget.onHotspotTap!(hs);
            break;
          }
        }
      },
      child: Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.surfaceHover.withValues(alpha: 0.5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // 1. Technical Grid & Radar
            Positioned.fill(
              child: CustomPaint(
                painter: _ArenaMapPainter(
                  pulseValue: _pulseController.value,
                  hotspots: widget.hotspots,
                ),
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
                'LIVE SECTOR SCAN...'.toUpperCase(),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 7,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArenaMapPainter extends CustomPainter {
  final double pulseValue;
  final List<MatchHotspot>? hotspots;
  _ArenaMapPainter({required this.pulseValue, this.hotspots});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;

    // 1. Draw Stylized Dotted World Map
    _drawWorldDots(canvas, size, paint);

    // 2. Draw Radar Sweep (Rotating line)
    _drawRadarSweep(canvas, size);

    // 3. Draw Hotspots
    if (hotspots != null) {
      for (final hs in hotspots!) {
        _drawPing(canvas, Offset(hs.relativePosition.dx * size.width, hs.relativePosition.dy * size.height), hs.heatLevel);
      }
    } else {
      // Default mock pings if no data provided
      _drawPing(canvas, Offset(size.width * 0.48, size.height * 0.45), 0.8);
      _drawPing(canvas, Offset(size.width * 0.55, size.height * 0.48), 0.5);
    }
  }

  void _drawWorldDots(Canvas canvas, Size size, Paint paint) {
    const int rows = 20;
    const int cols = 40;
    final double cellW = size.width / cols;
    final double cellH = size.height / rows;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        bool isLand = false;
        if (r > 3 && r < 8 && c > 4 && c < 12) isLand = true; // Americas
        if (r >= 8 && r < 16 && c > 8 && c < 12) isLand = true;
        if (r > 3 && r < 14 && c > 18 && c < 24) isLand = true; // Europe/Africa
        if (r > 3 && r < 10 && c > 24 && c < 34) isLand = true; // Asia
        if (r > 13 && r < 17 && c > 30 && c < 36) isLand = true; // Aus
        if (isLand) {
          canvas.drawCircle(Offset(c * cellW, r * cellH), 1.0, paint);
        }
      }
    }
  }

  void _drawRadarSweep(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.sqrt(size.width * size.width + size.height * size.height) / 2;
    final angle = pulseValue * 2 * math.pi;

    final sweepPaint = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: angle - 0.5,
        endAngle: angle,
        colors: [Colors.transparent, AppColors.primary.withValues(alpha: 0.15)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, sweepPaint);
    
    // Sweep line
    final lineEnd = Offset(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle));
    canvas.drawLine(center, lineEnd, Paint()..color = AppColors.primary.withValues(alpha: 0.2)..strokeWidth = 1.5);
  }

  void _drawPing(Canvas canvas, Offset pos, double heat) {
    final double pingRadius = 40 * ((pulseValue * 2) % 1.0);
    final double opacity = (1.0 - ((pulseValue * 2) % 1.0)).clamp(0.0, 1.0);

    final pingPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: opacity * 0.3 * heat)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(pos, pingRadius, pingPaint);
    canvas.drawCircle(pos, 3, Paint()..color = AppColors.primary.withValues(alpha: 0.8 * heat));
  }

  @override
  bool shouldRepaint(covariant _ArenaMapPainter oldDelegate) => true;
}


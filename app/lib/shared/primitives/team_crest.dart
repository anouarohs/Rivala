// v18 D2.003 — TeamCrest, the v13 colored disc with team code.
//
// CustomPainter implementation (60fps safe): one canvas pass with
// linear gradient + inner specular + dark inset. Avoids the 3+ DOM
// layers used in v13 web and renders crisp at any DPR.

import 'package:flutter/material.dart';

class TeamCrest extends StatelessWidget {
  const TeamCrest({
    super.key,
    required this.code,
    required this.primaryColor,
    this.secondaryColor,
    this.size = 44,
  });

  final String code;
  final Color primaryColor;
  final Color? secondaryColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c2 = secondaryColor ?? primaryColor;
    return RepaintBoundary(
      child: Semantics(
        label: code,
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _CrestPainter(
              primary: primaryColor,
              secondary: c2,
            ),
            child: Center(
              child: Text(
                code,
                style: TextStyle(
                  fontFamily: 'Anton',
                  fontWeight: FontWeight.w400,
                  fontSize: size * 0.34,
                  color: Colors.white,
                  letterSpacing: 0.5,
                  shadows: const [
                    Shadow(
                      color: Color(0x66000000),
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CrestPainter extends CustomPainter {
  _CrestPainter({required this.primary, required this.secondary});

  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = size.width / 2;
    final center = Offset(radius, radius);

    // Body — diagonal gradient primary → secondary.
    final body = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary, secondary],
      ).createShader(rect);
    canvas.drawCircle(center, radius - 1, body);

    // Outer rim (1px translucent white).
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawCircle(center, radius - 0.5, rim);

    // Top specular (35% white, top-left arc).
    final specRect = Rect.fromCircle(
      center: center.translate(-radius * 0.18, -radius * 0.22),
      radius: radius * 0.85,
    );
    final spec = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.30),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(specRect)
      ..blendMode = BlendMode.softLight;
    canvas.drawCircle(center, radius - 1, spec);

    // Bottom inner shadow (30% black) — gives the crest depth.
    final shadowRect = Rect.fromCircle(
      center: center.translate(0, radius * 0.4),
      radius: radius * 0.9,
    );
    final shadow = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.black.withValues(alpha: 0.35),
          Colors.black.withValues(alpha: 0),
        ],
      ).createShader(shadowRect)
      ..blendMode = BlendMode.darken;
    canvas.drawCircle(center, radius - 1, shadow);
  }

  @override
  bool shouldRepaint(_CrestPainter old) =>
      old.primary != primary || old.secondary != secondary;
}

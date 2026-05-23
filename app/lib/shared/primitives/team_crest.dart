// v18 D2.003 — TeamCrest, the v13 colored disc with team code.
//
// v18.0.2 update: when the team is in the bundled crest registry
// (app/assets/clubs/svg/), render the SVG directly. Otherwise fall back to
// the CustomPainter monogram (legacy path: gradient body + ring + specular
// + dark inset + Anton 2-3 letter monogram).
//
// Both code paths render at the same size and both look identical across
// iOS / Android / Web — the SVG path is just a polished version with the
// official-style monogram baked into the asset.

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/branding/club_crest_assets.dart';

class TeamCrest extends StatelessWidget {
  const TeamCrest({
    super.key,
    required this.code,
    required this.primaryColor,
    this.teamName,
    this.secondaryColor,
    this.size = 44,
  });

  /// Display monogram (2-3 letters) used by the CustomPainter fallback.
  final String code;

  /// Primary brand color, used by the CustomPainter fallback.
  final Color primaryColor;

  /// Optional secondary brand color for the diagonal gradient end stop.
  final Color? secondaryColor;

  /// Optional full team name. When provided AND the team has a bundled
  /// SVG crest, we render the SVG instead of the painter — visually
  /// crisper and identical across platforms.
  final String? teamName;

  final double size;

  @override
  Widget build(BuildContext context) {
    final svgPath = clubCrestAsset(teamName);
    if (svgPath != null) {
      return RepaintBoundary(
        child: Semantics(
          label: teamName ?? code,
          child: SizedBox(
            width: size,
            height: size,
            child: SvgPicture.asset(
              svgPath,
              width: size,
              height: size,
              fit: BoxFit.contain,
            ),
          ),
        ),
      );
    }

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

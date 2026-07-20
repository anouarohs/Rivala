import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// S116 Passe 2 — the hex "field" texture behind dark surfaces.
///
/// This is what gives the Claude Design prototype its depth: the background
/// is never a flat fill, it carries a barely-there hexagonal weave that
/// catches the eye without competing with content. Our screens were flat
/// `#050E12`, which is exactly why they read as "cheap" next to it.
///
/// Painted rather than tiled from `assets/textures/pattern_field.svg`: the
/// tile is four straight strokes, so a painter is cheaper than decoding and
/// repeating an SVG on every frame, and it lets the opacity follow the
/// surface it sits on. The asset stays the design reference.
///
/// Deliberately static — no animation. A background that moves steals
/// attention from live scores, which are the only thing on screen that
/// should feel alive.
class FieldPatternBg extends StatelessWidget {
  const FieldPatternBg({
    super.key,
    this.child,
    this.opacity = 0.05,
    this.cell = 56,
    this.color,
  });

  final Widget? child;

  /// Stroke alpha. The design tile ships `.05` — above ~`.08` the weave
  /// starts reading as a grid and flattens the surface instead of lifting it.
  final double opacity;

  /// Tile width in logical pixels (the design tile is 56×97).
  final double cell;

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FieldPatternPainter(
        opacity: opacity,
        cell: cell,
        color: color ?? AppColors.foreground,
      ),
      // A background must never dictate its own size: with no child it
      // expands to fill, with one it takes the child's size.
      child: child ?? const SizedBox.expand(),
    );
  }
}

class _FieldPatternPainter extends CustomPainter {
  const _FieldPatternPainter({
    required this.opacity,
    required this.cell,
    required this.color,
  });

  final double opacity;
  final double cell;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || cell <= 0) return;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: opacity);

    // Source tile is 56 wide × 97 tall; keep that ratio at any [cell].
    final w = cell;
    final h = cell * (97 / 56);
    final hex = _hexPath(w, h);

    // Odd rows are offset by half a cell — that stagger is what makes it
    // read as a honeycomb rather than as columns.
    final cols = (size.width / w).ceil() + 2;
    final rows = (size.height / (h * 0.665)).ceil() + 2;

    for (var row = 0; row < rows; row++) {
      final dy = row * h * 0.665;
      final dx = row.isOdd ? -w / 2 : 0.0;
      for (var col = -1; col < cols; col++) {
        canvas
          ..save()
          ..translate(col * w + dx, dy);
        canvas.drawPath(hex, paint);
        canvas.restore();
      }
    }
  }

  /// One tile: the hexagon plus the three connector stubs of the source SVG.
  Path _hexPath(double w, double h) {
    double x(double f) => f * w / 56;
    double y(double f) => f * h / 97;
    return Path()
      ..moveTo(x(28), y(0))
      ..lineTo(x(56), y(16.2))
      ..lineTo(x(56), y(48.5))
      ..lineTo(x(28), y(64.7))
      ..lineTo(x(0), y(48.5))
      ..lineTo(x(0), y(16.2))
      ..close()
      ..moveTo(x(28), y(64.7))
      ..lineTo(x(28), y(97))
      ..moveTo(x(0), y(48.5))
      ..lineTo(x(0), y(80.8))
      ..moveTo(x(56), y(48.5))
      ..lineTo(x(56), y(80.8));
  }

  @override
  bool shouldRepaint(covariant _FieldPatternPainter old) =>
      old.opacity != opacity || old.cell != cell || old.color != color;
}

/// Celebration rays — the gold spokes behind a reward moment.
/// Wraps `assets/fx/fx_rays.svg`'s geometry as a painter so it can be
/// scaled and tinted per moment without shipping a second SVG variant.
class CelebrationRays extends StatelessWidget {
  const CelebrationRays({
    super.key,
    this.size = 240,
    this.color = AppColors.goldBrand,
    this.spokes = 12,
  });

  final double size;
  final Color color;
  final int spokes;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.square(size),
        painter: _RaysPainter(color: color, spokes: spokes),
      ),
    );
  }
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter({required this.color, required this.spokes});

  final Color color;
  final int spokes;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    // Half-width of a spoke at the rim, from the design tile (8/120).
    final spread = r * (8 / 120);

    for (var i = 0; i < spokes; i++) {
      // Alternating opacity is what stops it looking like a flat starburst.
      final alpha = i.isEven ? 0.09 : 0.05;
      final angle = (2 * math.pi / spokes) * i;
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(angle);
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(-spread, -r)
        ..lineTo(spread, -r)
        ..close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: alpha));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _RaysPainter old) =>
      old.color != color || old.spokes != spokes;
}

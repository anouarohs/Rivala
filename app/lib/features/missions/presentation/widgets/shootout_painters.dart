import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// Shootout mini-game visual module — extracted from shootout_screen.dart
/// in v18.0.17 (pure cut, no behavioural change).
///
/// Public surface (consumed by ShootoutScreen's State):
///   - [ShootoutStatChip]            stats label + value chip
///   - [ShootoutGoalFramePainter]    chrome goal posts + diagonal net
///   - [ShootoutPitchPerspectivePainter] vanishing-point pitch perspective
///   - [ShootoutGoalkeeper]          the keeper (Claude Design `keeper.svg`)
///   - [ShootoutBall]                the ball (Claude Design `ball.svg`)
///
/// S117 — the hand-painted keeper silhouette and the `Icons.sports_soccer`
/// ball are replaced by the Claude Design vector assets. _GoalkeeperPainter
/// survives ONLY as the one-frame placeholder while the SVG decodes (and as
/// the offline fallback), so a slow asset load never shows an empty goal.

/// Claude Design game assets (declared in pubspec under `assets/game/`).
const String _kKeeperAsset = 'assets/game/keeper.svg';
const String _kBallAsset = 'assets/game/ball.svg';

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

/// The keeper — Claude Design `assets/game/keeper.svg` (amber kit, white
/// gloves, dark shorts, jersey #1), lit Rivala-side.
///
/// The asset ships fixed colours; the amber kit (#FFB640→#E08900, the same
/// family as [AppColors.warning]) reads on #050E12 but the shorts/boots
/// (#0A141D) would dissolve into the anchor. flutter_svg silently drops
/// `<filter>`, so the separation is done in Flutter:
///   1. ambient floodlight halo (kept from S106),
///   2. a blurred teal-tinted copy of the silhouette = rim light,
///   3. the asset itself.
/// No purple anywhere (doctrine).
///
/// One asset defect is patched at load time: the jersey number is an SVG
/// `<text>` node asking for `'JetBrains Mono'`, a family Rivala registers as
/// `JetBrainsMono` — it never resolves, and flutter_svg paints a tofu box on
/// the chest (caught by the golden). The node is stripped from the markup and
/// the numeral is re-drawn with the scoreboard face.
class ShootoutGoalkeeper extends StatelessWidget {
  const ShootoutGoalkeeper({super.key, this.height = 76});

  /// Rendered height in logical px; width follows the asset's 120×132 box
  /// so the keeper is never squashed.
  final double height;

  static const double _aspect = 120 / 132;

  @override
  Widget build(BuildContext context) {
    final width = height * _aspect;
    final fallback = CustomPaint(
      size: Size(width, height),
      painter: _GoalkeeperPainter(),
    );

    return SizedBox(
      width: width,
      height: height,
      child: FutureBuilder<String>(
        future: _keeperMarkup,
        builder: (context, snapshot) {
          final markup = snapshot.data;
          return Stack(
            alignment: Alignment.center,
            children: [
              // 1. Ambient floodlight halo — the keeper reads as a lit figure.
              Positioned.fill(
                child: CustomPaint(painter: _KeeperHaloPainter()),
              ),
              if (markup == null)
                fallback
              else ...[
                // 2. Teal rim light (static blur, never animated).
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.55,
                    child: ImageFiltered(
                      imageFilter:
                          ui.ImageFilter.blur(sigmaX: 2.4, sigmaY: 2.4),
                      child: SvgPicture.string(
                        markup,
                        fit: BoxFit.contain,
                        colorFilter: const ColorFilter.mode(
                          AppColors.jerseyTealMid,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
                // 3. The asset.
                SvgPicture.string(
                  markup,
                  width: width,
                  height: height,
                  fit: BoxFit.contain,
                ),
                // 4. Jersey number, brand face (replaces the asset's
                //    unresolvable <text> node). Dark ink on the amber kit,
                //    exactly where the asset placed it (y≈46% of the box).
                Align(
                  alignment: const Alignment(0, -0.11),
                  child: Text(
                    _kKeeperNumber,
                    style: BrandTypography.speed(
                      fontSize: height * 0.155,
                      color: AppColors.jetBlack.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Keeper jersey number. Not user copy (it is asset content baked into the
/// Claude Design kit), so no `.tr()` — it is a glyph on a shirt.
const String _kKeeperNumber = '1';

/// Lazily loaded once per isolate (top-level finals are lazy in Dart), then
/// cached by flutter_svg keyed on the string.
final Future<String> _keeperMarkup = _loadKeeperMarkup();

Future<String> _loadKeeperMarkup() async {
  final raw = await rootBundle.loadString(_kKeeperAsset);
  return raw.replaceAll(
    RegExp(r'<text\b[^>]*>.*?</text>', dotAll: true),
    '',
  );
}

/// The ball — Claude Design `assets/game/ball.svg` (radial white→grey body,
/// dark panels, specular highlight). Drop shadow + white glow are kept from
/// the previous `Icons.sports_soccer` chip so the ball still detaches from
/// the net; the spin/ballistic/perspective transforms live in the screen.
class ShootoutBall extends StatelessWidget {
  const ShootoutBall({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Both shadows are RADIALLY SYMMETRIC on purpose: the screen spins
        // the ball 3π during the flight, and an offset drop shadow would
        // orbit around it. A ball in the air is lit ambiently anyway.
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 8,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.32),
            blurRadius: 14,
            spreadRadius: -3,
          ),
        ],
      ),
      child: SvgPicture.asset(
        _kBallAsset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.sports_soccer,
            size: size * 0.875,
            color: AppColors.jetBlack,
          ),
        ),
      ),
    );
  }
}

/// Ambient halo behind the keeper (extracted from the S106 painter so the
/// SVG keeps its floodlit read).
class _KeeperHaloPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(
      Offset(w / 2, h * 0.42),
      w * 0.52,
      Paint()
        ..color = AppColors.jerseyTealMid.withValues(alpha: 0.18)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.28),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// S106 monochrome-teal silhouette. Since S117 it is no longer the shipped
/// keeper — it is the placeholder painted while `keeper.svg` decodes.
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

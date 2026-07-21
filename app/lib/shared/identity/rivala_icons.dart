import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// RIVALA IDENTITY SYSTEM — v14 Premium Overhaul
///
/// Custom SVG-based icon system replacing all Material Icons in navigation,
/// CTAs, and branded surfaces. Inspired by Apple Sports, FotMob, Linear.
///
/// Usage: `RivalaIcons.coin(size: 24)` or `RivalaCoinFab(isLive: true)`

class RivalaIcons {
  RivalaIcons._();

  /// The R-Coin — Claude Design V2 vector coin. Used in:
  /// - Center FAB (navbar)
  /// - Coin balance chips
  /// - Store/wallet headers
  /// - Reward overlays
  ///
  /// S117 — serves the DESIGN asset (`assets/coins/v2/coin_r.svg`), not the
  /// hand-painted coin. Founder call, and it is his brand: the design coin
  /// carries the same "clash" geometry as the brand mark, so coin and logo
  /// finally read as one system. The painter is kept below only as the
  /// decode placeholder, so a coin is never a blank hole mid-load.
  ///
  /// Two variants ship: the full coin, and a simplified one tuned for small
  /// sizes — below ~28 px the detailed rim would turn to mud.
  static Widget coin({double size = 24, bool animated = false}) {
    final asset = size <= 28
        ? 'assets/coins/v2/coin_r_small.svg'
        : 'assets/coins/v2/coin_r.svg';
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      // Not decorative: the coin denotes the currency wherever it appears.
      semanticsLabel: 'R-Coin',
      placeholderBuilder: (_) => _RCoinPainter(size: size, animated: animated),
    );
  }

  /// Streak flame — replaces 🔥 emoji everywhere.
  /// intensity: 1=teal, 2=amber, 3=red
  static Widget flame({double size = 20, int intensity = 2}) {
    final color = intensity >= 3
        ? AppColors.loss
        : intensity >= 2
            ? AppColors.warning
            : AppColors.primary;
    return Icon(Icons.local_fire_department_rounded, color: color, size: size);
  }

  /// Trophy — replaces 🏆 emoji. Tier-colored.
  static Widget trophy({double size = 20, String tier = 'gold'}) {
    final color = tier == 'gold'
        ? AppColors.goldHi
        : tier == 'silver'
            ? AppColors.silverIcon
            : AppColors.bronzeTrophy; // bronze
    return Icon(Icons.emoji_events_rounded, color: color, size: size);
  }

  /// Shield verified — replaces raw Icons.verified
  static Widget verified({double size = 18, Color? color}) {
    return Icon(Icons.verified_rounded,
        color: color ?? AppColors.primary, size: size);
  }

  /// Premium crown
  static Widget crown({double size = 20}) {
    return Icon(Icons.workspace_premium_rounded,
        color: AppColors.warning, size: size);
  }

  /// Target — for "Lock my pick" CTAs
  static Widget target({double size = 24, Color? color}) {
    return Icon(Icons.gps_fixed_rounded,
        color: color ?? AppColors.primary, size: size);
  }

  /// Bolt — replaces ⚡ emoji
  static Widget bolt({double size = 20, Color? color}) {
    return Icon(Icons.bolt_rounded,
        color: color ?? AppColors.warning, size: size);
  }
}

/// The premium R-Coin widget — a gold 3D coin with the R monogram.
/// Used as the center FAB in the navbar (replaces GoalPost).
class _RCoinPainter extends StatelessWidget {
  const _RCoinPainter({required this.size, this.animated = false});
  final double size;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _CoinCustomPainter(),
    );
  }
}

class _CoinCustomPainter extends CustomPainter {
  // v18.3.49 — premium mint, rebuilt to coin_hero_face.png:
  // metallic sweep edge + inner knurl · sweep-lit bevel rim · warm radial
  // face (goldHi→brand→elite→deep) · struck groove pair · ANGULAR beveled
  // R monogram (extruded shadow + bright bevel frame + inset darker face)
  // · specular ellipse + soft sheen. Vector-only (scalable, on-doctrine).
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final circle = Rect.fromCircle(center: c, radius: r);

    // 1. Milled edge — metallic sweep disc (face covers the center).
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = SweepGradient(
          transform: GradientRotation(-math.pi / 2),
          colors: const [
            AppColors.goldHi,
            AppColors.goldDeep,
            AppColors.goldBrand,
            AppColors.goldShadow,
            AppColors.goldElite,
            AppColors.goldDeep,
            AppColors.goldHi,
          ],
          stops: const [0.0, 0.18, 0.38, 0.55, 0.72, 0.88, 1.0],
        ).createShader(circle),
    );

    // 2. Knurl — fine dark ticks INSIDE the edge (never past the rim).
    if (r >= 13) {
      final tick = Paint()
        ..color = AppColors.goldShadow.withValues(alpha: 0.55)
        ..strokeWidth = math.max(r * 0.028, 0.6);
      const n = 56;
      for (var i = 0; i < n; i++) {
        final a = (i / n) * 2 * math.pi;
        final o = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(c + o * (r * 0.905), c + o * (r * 0.985), tick);
      }
    }

    // 3. Bevel rim — sweep-lit ring (the 3D coin edge reflection).
    canvas.drawCircle(
      c,
      r * 0.865,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.075
        ..shader = SweepGradient(
          transform: GradientRotation(-math.pi / 2 - math.pi / 5),
          colors: const [
            AppColors.goldHi,
            AppColors.goldShadow,
            AppColors.goldElite,
            AppColors.goldShadow,
            AppColors.goldHi,
          ],
          stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
        ).createShader(circle),
    );

    // 4. Face — rich warm radial, light from top-left.
    final faceR = r * 0.83;
    final faceRect = Rect.fromCircle(center: c, radius: faceR);
    canvas.drawCircle(
      c,
      faceR,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.38),
          radius: 1.30,
          colors: [
            AppColors.goldHi,
            AppColors.goldBrand,
            AppColors.goldElite,
            AppColors.goldDeep,
          ],
          stops: [0.0, 0.20, 0.52, 0.98],
        ).createShader(faceRect),
    );

    // 5. Struck groove pair — dark cut + light catch just inside it.
    canvas.drawCircle(
      c,
      faceR * 0.87,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(r * 0.018, 0.7)
        ..color = const Color(0x38000000),
    );
    canvas.drawCircle(
      c,
      faceR * 0.83,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(r * 0.012, 0.5)
        ..color = const Color(0x2EFFFFFF),
    );

    // 6. The R — angular beveled monogram (hero-coin geometry).
    final rH = r * 1.02;
    final ext = math.max(r * 0.045, 0.8); // extrusion depth
    final rBounds = Rect.fromCenter(center: c, width: rH, height: rH);
    // 6a. extruded shadow (light comes from top-left).
    canvas.drawPath(
      _buildRPath(c + Offset(ext, ext), rH),
      Paint()..color = AppColors.goldShadow.withValues(alpha: 0.9),
    );
    // 6b. bevel frame — bright diagonal gradient on the full monogram.
    canvas.drawPath(
      _buildRPath(c, rH),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF3C4), AppColors.goldBrand],
        ).createShader(rBounds),
    );
    // 6c. inset face — slightly darker plateau = the faceted 3D read.
    canvas.drawPath(
      _buildRPath(c, rH * 0.84),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.goldBrand, AppColors.goldElite],
        ).createShader(rBounds),
    );

    // 7. Specular ellipse — the key 3D highlight, tilted top-left.
    canvas.save();
    canvas.translate(c.dx - r * 0.30, c.dy - r * 0.36);
    canvas.rotate(-math.pi / 5);
    final spec = Paint()..color = Colors.white.withValues(alpha: 0.20);
    if (r >= 10) {
      spec.maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.06);
    }
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 0.44, height: r * 0.24),
      spec,
    );
    canvas.restore();

    // 8. Soft sheen — broad top-left glow, no hard edge.
    canvas.drawCircle(
      c,
      faceR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.55, -0.60),
          radius: 0.95,
          colors: [
            Colors.white.withValues(alpha: 0.13),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(faceRect),
    );
  }

  /// S116 Passe 1 — the coin's R is ITALIC, like the brand wordmark.
  ///
  /// The founder asked repeatedly for the coin and the main logo to be
  /// coherent. They were not: `wordmark_v18.png` sets RIVALA in a slanted,
  /// bevelled letterform while the coin's R stood upright — the same letter
  /// drawn two different ways. Claude Design proposed solving this with an
  /// abstract two-triangle "clash" mark shared by both, but rendered
  /// (test/golden/goldens/coin_branding_v2.png) it reads as a bowtie, dies
  /// below 24 px and evokes neither football nor Rivala — so the coherence
  /// is built on the founder's own validated wordmark instead.
  ///
  /// Shear anchored on the BASELINE: the foot stays put, the top leans
  /// right, which is what italic actually is (a slid letter, not a rotated
  /// one — rotating would tilt the bowl and break the chamfers).
  static const double _kItalicSlant = 0.20; // ≈ 11.3°, matches the wordmark

  // Angular chamfered R matching coin_hero_face.png — straight segments
  // only (no curves): chamfered bowl, kicked leg, hexagonal counter.
  // [height] is the monogram height; width = height * 0.80.
  Path _buildRPath(Offset center, double height) {
    final w = height * 0.80;
    final h = height;
    final left = center.dx - w / 2;
    final top = center.dy - h / 2;
    double x(double f) => left + f * w;
    double y(double f) => top + f * h;

    final outer = Path()
      ..moveTo(x(0.16), y(0.0)) // top edge (after top-left chamfer)
      ..lineTo(x(0.78), y(0.0))
      ..lineTo(x(1.0), y(0.17)) // chamfer into bowl right
      ..lineTo(x(1.0), y(0.40))
      ..lineTo(x(0.86), y(0.54)) // chamfer bowl bottom-right
      ..lineTo(x(0.62), y(0.54)) // bowl bottom → leg root
      ..lineTo(x(1.0), y(1.0)) // leg outer edge
      ..lineTo(x(0.70), y(1.0)) // leg foot
      ..lineTo(x(0.30), y(0.64)) // leg inner edge back to stem
      ..lineTo(x(0.30), y(1.0)) // stem right edge down
      ..lineTo(x(0.0), y(1.0)) // stem foot
      ..lineTo(x(0.0), y(0.13)) // stem left edge up
      ..close(); // top-left chamfer

    // Hexagonal counter — the angular hole in the bowl.
    final counter = Path()
      ..moveTo(x(0.30), y(0.16))
      ..lineTo(x(0.68), y(0.16))
      ..lineTo(x(0.80), y(0.26))
      ..lineTo(x(0.80), y(0.36))
      ..lineTo(x(0.68), y(0.42))
      ..lineTo(x(0.30), y(0.42))
      ..close();

    final glyph = Path.combine(PathOperation.difference, outer, counter);

    // Shear about the baseline: x' = x + slant * (yBottom - y).
    // Matrix4 applies x' = x + m01·y + m03, so m01 = -slant and the
    // translation carries slant·yBottom.
    final yBottom = y(1.0);
    final italic = Matrix4.identity()
      ..setEntry(0, 1, -_kItalicSlant)
      ..setEntry(0, 3, _kItalicSlant * yBottom);
    // Re-centre horizontally: the shear pushes the glyph right by half its
    // height on average, which would knock the monogram off the coin's axis.
    italic.setEntry(0, 3, italic.entry(0, 3) - _kItalicSlant * h / 2);

    return glyph.transform(italic.storage);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The center FAB widget for the navbar — replaces GoalPostIcon.
/// A premium gold R-Coin with glow, pulse when live.
class RivalaCoinFab extends StatelessWidget {
  const RivalaCoinFab({
    required this.isLive,
    this.size = 50,
    super.key,
  });

  final bool isLive;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size + 14,
      height: size + 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.background,
        border: Border.all(
          color: isLive
              ? AppColors.loss.withValues(alpha: 0.6)
              : AppColors.goldBrand.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isLive
                ? AppColors.loss.withValues(alpha: 0.25)
                : AppColors.goldBrand.withValues(alpha: 0.25),
            blurRadius: 20,
            spreadRadius: -2,
          ),
          const BoxShadow(
            color: Color(0x40000000),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: CustomPaint(
        size: Size(size, size),
        painter: _CoinCustomPainter(),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// S112 — RIVALA brand mark v2, faithful to the canonical `logo_v3.png`.
///
/// The prior version stripped the football "to avoid an indie-game look",
/// but the real brand asset (assets/branding/logo_v3.png) DOES carry an
/// integrated ball + a speed cut — that removal was the drift the founder
/// flagged ("le logo tu l'as mal fait"). This rebuilds the true mark,
/// premium (a minimal shaded sphere, not a cartoon), vector-only:
///
///   - Anton italic 900 wordmark "RIVALA"
///   - integrated football sphere on the trailing A (radial-shaded,
///     restrained pentagon motif — reads premium, not toy)
///   - a teal speed-slash under the mark (skewed motion accent)
///   - optional teal gradient on the "LA" suffix when [accent]
class RivalaLogo extends StatelessWidget {
  const RivalaLogo({
    super.key,
    this.size = 32,
    this.color,
    this.showTagline = false,
    this.accent = true,
    // Legacy compat — kept so existing call sites don't break.
    this.isSmall = false,
  });

  final double size;
  final Color? color;
  final bool showTagline;

  /// Teal accent on the "LA" suffix + the speed-slash + the ball rim.
  final bool accent;

  /// Legacy param kept for backward compat — no effect.
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    final base = color ?? AppColors.foreground;
    final teal = AppColors.primary;

    TextStyle wordStyle(Color c) => TextStyle(
          fontFamily: 'Anton',
          fontSize: size,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w900,
          color: c,
          letterSpacing: -size * 0.02,
          height: 0.95,
        );

    Widget word = Text('RIVALA', style: wordStyle(base));
    if (accent) {
      word = ShaderMask(
        shaderCallback: (rect) => LinearGradient(
          colors: [base, base, teal, teal],
          stops: const [0, 0.66, 0.80, 1],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(rect),
        child: Text('RIVALA', style: wordStyle(Colors.white)),
      );
    }

    // The wordmark + the ball floating clear at the top-right shoulder
    // (v3 spec: it rides above-right of the trailing A, not on top of it).
    final ball = size * 0.46;
    final mark = Stack(
      clipBehavior: Clip.none,
      children: [
        word,
        Positioned(
          right: -ball * 0.62,
          top: -ball * 0.52,
          child: CustomPaint(
            size: Size(ball, ball),
            painter: _FootballMark(rim: accent ? teal : base),
          ),
        ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        mark,
        if (accent) ...[
          SizedBox(height: size * 0.10),
          // Speed slash — a skewed teal → transparent motion cut.
          Transform(
            transform: Matrix4.skewX(-0.5),
            child: Container(
              width: size * 1.15,
              height: size * 0.07,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.04),
                gradient: LinearGradient(
                  colors: [teal, teal.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ],
        if (showTagline) ...[
          SizedBox(height: size * 0.18),
          Text(
            'app.tagline_caps'.tr(),
            style: BrandTypography.mono(
              fontSize: size * 0.22,
              fontWeight: FontWeight.w600,
              color: base.withValues(alpha: 0.55),
              letterSpacing: size * 0.04,
            ),
          ),
        ],
      ],
    );
  }
}

/// A minimal, premium football sphere — radial shading (top-left light),
/// one central pentagon + short seams. Restrained so it reads as a crafted
/// mark, never a cartoon sticker.
class _FootballMark extends CustomPainter {
  const _FootballMark({required this.rim});
  final Color rim;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final rect = Rect.fromCircle(center: c, radius: r);

    // 1. Shaded white sphere.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.42, -0.42),
          radius: 1.05,
          colors: [Color(0xFFFFFFFF), Color(0xFFDCE2E9), Color(0xFF9AA5B2)],
          stops: [0.0, 0.6, 1.0],
        ).createShader(rect),
    );

    // 2. Central pentagon (the ball motif), dark ink.
    final ink = Paint()..color = const Color(0xFF0B1A22);
    final pr = r * 0.34;
    final pent = Path();
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final p = c + Offset(math.cos(a), math.sin(a)) * pr;
      i == 0 ? pent.moveTo(p.dx, p.dy) : pent.lineTo(p.dx, p.dy);
    }
    pent.close();
    canvas.drawPath(pent, ink);

    // 3. Short seams from each pentagon vertex to the rim.
    final seam = Paint()
      ..color = const Color(0x2A0B1A22)
      ..strokeWidth = r * 0.055
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + dir * pr, c + dir * (r * 0.94), seam);
    }

    // 4. Teal brand rim (thin) — ties the ball to the mark.
    canvas.drawCircle(
      c,
      r - r * 0.03,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.06
        ..color = rim.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _FootballMark old) => old.rim != rim;
}

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// RIVALA IDENTITY SYSTEM — v14 Premium Overhaul
///
/// Custom SVG-based icon system replacing all Material Icons in navigation,
/// CTAs, and branded surfaces. Inspired by Apple Sports, FotMob, Linear.
///
/// Usage: `RivalaIcons.coin(size: 24)` or `RivalaCoinFab(isLive: true)`

class RivalaIcons {
  RivalaIcons._();

  /// The R-Coin — gold 3D coin with embossed R. Used in:
  /// - Center FAB (navbar)
  /// - Coin balance chips
  /// - Store/wallet headers
  /// - Reward overlays
  static Widget coin({double size = 24, bool animated = false}) {
    return _RCoinPainter(size: size, animated: animated);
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
        ? const Color(0xFFFFE269)
        : tier == 'silver'
            ? const Color(0xFFE0E5E9)
            : const Color(0xFFE8A872);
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
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer rim (dark gold)
    final rimPaint = Paint()..color = const Color(0xFF5C3F0A);
    canvas.drawCircle(center, radius, rimPaint);

    // Coin face gradient (gold radial)
    final facePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        radius: 1.0,
        colors: const [
          Color(0xFFFFE36A),
          Color(0xFFF5C518),
          Color(0xFF8E6713),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.93));
    canvas.drawCircle(center, radius * 0.93, facePaint);

    // Inner ring (subtle)
    final ringPaint = Paint()
      ..color = const Color(0x28000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius * 0.78, ringPaint);

    // Dotted inner ring
    final dotRingPaint = Paint()
      ..color = const Color(0x33FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    canvas.drawCircle(center, radius * 0.78, dotRingPaint);

    // R letter (debossed dark)
    final rPath = _buildRPath(center, radius * 0.45);
    final rShadowPaint = Paint()..color = const Color(0xFF5C3F0A);
    canvas.drawPath(rPath, rShadowPaint);

    // R letter (highlight offset)
    final rHighlightPath = _buildRPath(
      Offset(center.dx, center.dy - 0.5),
      radius * 0.45,
    );
    final rHighlightPaint = Paint()..color = const Color(0x42FFE36A);
    canvas.drawPath(rHighlightPath, rHighlightPaint);

    // Top gloss highlight
    final glossPath = Path()
      ..moveTo(center.dx - radius * 0.6, center.dy - radius * 0.5)
      ..quadraticBezierTo(
        center.dx,
        center.dy - radius * 0.9,
        center.dx + radius * 0.6,
        center.dy - radius * 0.5,
      )
      ..close();
    final glossPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0x8CFFFFFF),
          const Color(0x00FFFFFF),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(glossPath, glossPaint);
  }

  Path _buildRPath(Offset center, double scale) {
    // Simplified R glyph path
    final path = Path();
    final x = center.dx - scale * 0.5;
    final y = center.dy - scale;

    // Vertical stroke
    path.addRect(Rect.fromLTWH(x, y, scale * 0.22, scale * 2));

    // Top arc (head of R)
    path.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, scale * 0.9, scale * 0.85),
      Radius.circular(scale * 0.42),
    ));

    // Leg of R (diagonal)
    path.moveTo(x + scale * 0.45, y + scale * 0.85);
    path.lineTo(x + scale * 1.0, y + scale * 2);
    path.lineTo(x + scale * 0.7, y + scale * 2);
    path.lineTo(x + scale * 0.3, y + scale * 0.85);
    path.close();

    return path;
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
              : const Color(0xFFF5C518).withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isLive
                ? AppColors.loss.withValues(alpha: 0.25)
                : const Color(0xFFF5C518).withValues(alpha: 0.25),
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

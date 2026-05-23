// v18 D2.010 — StreakFlame: emoji flame + animated glow + dance.
//
// Used for streak badges (7/30/100/365), home streak banner, and any
// surface where we need to convey "the user has a multi-day rhythm".
//
// CustomPaint flame instead of an emoji so the glyph stays consistent
// across iOS/Android/web (emoji rendering varies). Outer halo is
// rarity-tinted via the optional `intensity` parameter:
//   1 → amber glow (7d, 30d streak)
//   2 → orange glow (100d streak)
//   3 → red glow (365d streak / live LEGEND tier)

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

class StreakFlame extends StatefulWidget {
  const StreakFlame({
    super.key,
    this.size = 32,
    this.intensity = 1,
  });

  final double size;

  /// 1 = amber, 2 = orange, 3 = red. Default 1 (≤ 30d streak).
  final int intensity;

  Color get _glowColor {
    if (intensity >= 3) return AppColors.live;
    if (intensity == 2) return AppColors.warning;
    return AppColors.amber;
  }

  Color get _coreColor {
    if (intensity >= 3) return AppColors.live;
    if (intensity == 2) return const Color(0xFFFF8C29);
    return AppColors.goldHi;
  }

  @override
  State<StreakFlame> createState() => _StreakFlameState();
}

class _StreakFlameState extends State<StreakFlame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.of(context).disableAnimations;
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Semantics(
        label: 'streak flame',
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(_controller.value);
              return CustomPaint(
                painter: _FlamePainter(
                  glow: widget._glowColor,
                  core: widget._coreColor,
                  phase: t,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FlamePainter extends CustomPainter {
  _FlamePainter({
    required this.glow,
    required this.core,
    required this.phase,
  });

  final Color glow;
  final Color core;

  /// 0..1 animation cycle position.
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final scale = 1 + 0.04 * math.sin(phase * math.pi);

    // Halo glow.
    final halo = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
      ..color = glow.withValues(alpha: 0.55);
    canvas.drawCircle(Offset(cx, h * 0.65), w * 0.42 * scale, halo);

    // Outer flame body — teardrop pointing up.
    final outerPath = Path()
      ..moveTo(cx, h * 0.10)
      ..cubicTo(
        cx + w * 0.30,
        h * 0.30,
        cx + w * 0.45,
        h * 0.55,
        cx + w * 0.30,
        h * 0.85,
      )
      ..cubicTo(
        cx + w * 0.10,
        h * 0.95,
        cx - w * 0.10,
        h * 0.95,
        cx - w * 0.30,
        h * 0.85,
      )
      ..cubicTo(
        cx - w * 0.45,
        h * 0.55,
        cx - w * 0.30,
        h * 0.30,
        cx,
        h * 0.10,
      )
      ..close();

    final outerFill = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, 0.4),
        radius: 0.9,
        colors: [
          core,
          glow,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(outerPath, outerFill);

    // Inner core — smaller flame, brighter, slight wiggle on phase.
    final wiggle = math.sin(phase * math.pi * 2) * w * 0.02;
    final innerPath = Path()
      ..moveTo(cx + wiggle, h * 0.30)
      ..cubicTo(
        cx + w * 0.18 + wiggle,
        h * 0.45,
        cx + w * 0.22,
        h * 0.65,
        cx + w * 0.15,
        h * 0.80,
      )
      ..cubicTo(
        cx + w * 0.05,
        h * 0.88,
        cx - w * 0.05,
        h * 0.88,
        cx - w * 0.15,
        h * 0.80,
      )
      ..cubicTo(
        cx - w * 0.22,
        h * 0.65,
        cx - w * 0.18 + wiggle,
        h * 0.45,
        cx + wiggle,
        h * 0.30,
      )
      ..close();

    final innerFill = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawPath(innerPath, innerFill);
  }

  @override
  bool shouldRepaint(_FlamePainter old) =>
      old.phase != phase || old.glow != glow || old.core != core;
}

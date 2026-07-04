// v18 D2.013 — AuroraBg: stadium aurora background with slow drift.
//
// Three radial gradients composed at different positions and offsets,
// animated on a 24s alternating cycle (per v13 spec). Used as the root
// background of the Home, Match detail, Wallet, and Profile screens —
// adds depth and motion without competing for attention.
//
// Single AnimationController, RepaintBoundary scoped, ~0.2ms/frame.
// Honours MediaQuery.disableAnimations (becomes static).

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

class AuroraBg extends StatefulWidget {
  const AuroraBg({
    super.key,
    this.intensity = 1.0,
    this.timeOfDay = AuroraTime.night,
    this.color1,
    this.color2,
  });

  /// 0..1 multiplier on every gradient alpha. Use 0.5 for muted screens
  /// (Wallet, Profile) and 1.0 for hero screens (Home, Match).
  final double intensity;

  /// `night` uses teal+cyan+gold aurora (default).
  /// `day` uses cyan+teal lighter blend.
  final AuroraTime timeOfDay;

  /// S102 Step 4 — Arena Wash. When provided, the first two radials lerp
  /// 60% from the brand palette toward these colors (e.g. the two club
  /// primaries on Match detail) while staying anchored to teal/cyan so
  /// the wash never turns garish. Null = pure brand aurora (default).
  final Color? color1;
  final Color? color2;

  @override
  State<AuroraBg> createState() => _AuroraBgState();
}

enum AuroraTime { night, day }

class _AuroraBgState extends State<AuroraBg>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 24),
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
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_controller.value);
          return CustomPaint(
            size: Size.infinite,
            painter: _AuroraPainter(
              phase: t,
              intensity: widget.intensity,
              isDay: widget.timeOfDay == AuroraTime.day,
              color1: widget.color1,
              color2: widget.color2,
            ),
          );
        },
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({
    required this.phase,
    required this.intensity,
    required this.isDay,
    this.color1,
    this.color2,
  });

  final double phase;
  final double intensity;
  final bool isDay;
  final Color? color1;
  final Color? color2;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()..color = AppColors.background;
    canvas.drawRect(Offset.zero & size, base);

    // Drift offset (max 5% width / height)
    final dx = (phase - 0.5) * size.width * 0.10;
    final dy = (phase - 0.5) * size.height * 0.06;

    final tealCenter = Offset(size.width * 0.80 + dx, dy);
    final cyanCenter = Offset(dx, size.height + dy);
    final goldCenter = Offset(size.width * 0.5 + dx, size.height * 0.6 + dy);

    final tealRadius = size.width * 0.9;
    final cyanRadius = size.width * 0.7;
    final goldRadius = size.width * 0.6;

    final tealAlpha = (isDay ? 0.06 : 0.16) * intensity;
    final cyanAlpha = (isDay ? 0.08 : 0.10) * intensity;
    final goldAlpha = (isDay ? 0.02 : 0.04) * intensity;

    // Arena Wash: lerp the brand radials 60% toward the club colors when
    // provided — anchored to teal/cyan so the base DNA still reads.
    final washTeal = color1 == null
        ? AppColors.primary
        : Color.lerp(AppColors.primary, color1, 0.6)!;
    final washCyan = color2 == null
        ? AppColors.accent
        : Color.lerp(AppColors.accent, color2, 0.6)!;

    canvas.drawCircle(
      tealCenter,
      tealRadius,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80)
        ..color = washTeal.withValues(alpha: tealAlpha),
    );
    canvas.drawCircle(
      cyanCenter,
      cyanRadius,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60)
        ..color = washCyan.withValues(alpha: cyanAlpha),
    );
    canvas.drawCircle(
      goldCenter,
      goldRadius,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80)
        ..color = AppColors.goldBrand.withValues(alpha: goldAlpha),
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.phase != phase ||
      old.intensity != intensity ||
      old.isDay != isDay ||
      old.color1 != color1 ||
      old.color2 != color2;
}

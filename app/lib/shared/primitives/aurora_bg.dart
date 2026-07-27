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

class _AuroraBgState extends State<AuroraBg> with TickerProviderStateMixin {
  // S119 — DEUX dérives, pas une (SPECS.md §10 : « les 2 blobs aurora
  // dérivent, 16s / 21s ease-in-out alternés »).
  //
  // Avant : un seul contrôleur à 24 s alimentait les trois blobs, donc le
  // fond entier glissait comme un bloc rigide et l'œil lisait un battement
  // mécanique. 16 et 21 sont volontairement quasi-premiers : leur motif
  // combiné ne se répète qu'au bout de ~5 min, ce qui donne l'impression
  // d'un fond qui respire au lieu d'une boucle. C'est exactement la raison
  // pour laquelle le coin a lui aussi deux périodes distinctes (3,4 s et
  // 2,6 s) dans la même spec.
  late final AnimationController _slow; // 21 s
  late final AnimationController _fast; // 16 s

  @override
  void initState() {
    super.initState();
    _slow = AnimationController(
      duration: const Duration(seconds: 21),
      vsync: this,
    );
    _fast = AnimationController(
      duration: const Duration(seconds: 16),
      vsync: this,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.of(context).disableAnimations;
    for (final c in <AnimationController>[_slow, _fast]) {
      if (reduce) {
        c.stop();
      } else if (!c.isAnimating) {
        c.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _slow.dispose();
    _fast.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[_slow, _fast]),
        builder: (context, _) {
          return CustomPaint(
            size: Size.infinite,
            painter: _AuroraPainter(
              phase: Curves.easeInOut.transform(_slow.value),
              phase2: Curves.easeInOut.transform(_fast.value),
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
    required this.phase2,
    required this.intensity,
    required this.isDay,
    this.color1,
    this.color2,
  });

  /// Dérive lente (21 s) — porte le blob teal et l'or.
  final double phase;

  /// Dérive rapide (16 s) — porte le blob cyan, en opposition.
  final double phase2;
  final double intensity;
  final bool isDay;
  final Color? color1;
  final Color? color2;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()..color = AppColors.background;
    canvas.drawRect(Offset.zero & size, base);

    // S119 — chaque blob suit SA dérive. Le cyan est mené par la phase
    // rapide et de signe opposé : les deux masses se croisent au lieu de
    // glisser ensemble, ce qui est toute la différence entre « ça bouge »
    // et « c'est vivant ». Amplitude ~40 px sur 390 (SPECS §10).
    final dxSlow = (phase - 0.5) * size.width * 0.10;
    final dySlow = (phase - 0.5) * size.height * 0.06;
    final dxFast = (0.5 - phase2) * size.width * 0.09;
    final dyFast = (phase2 - 0.5) * size.height * 0.05;

    final tealCenter = Offset(size.width * 0.80 + dxSlow, dySlow);
    final cyanCenter = Offset(dxFast, size.height + dyFast);
    final goldCenter =
        Offset(size.width * 0.5 + dxSlow * 0.6, size.height * 0.6 + dyFast);

    // …et respire : « scale 1.1 » de la spec, appliqué au rayon. Les deux
    // échelles sont pilotées par des phases différentes, donc le fond ne
    // gonfle jamais d'un bloc.
    final scaleSlow = 1 + 0.10 * phase;
    final scaleFast = 1 + 0.10 * phase2;

    final tealRadius = size.width * 0.9 * scaleSlow;
    final cyanRadius = size.width * 0.7 * scaleFast;
    final goldRadius = size.width * 0.6 * scaleSlow;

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
      old.phase2 != phase2 ||
      old.intensity != intensity ||
      old.isDay != isDay ||
      old.color1 != color1 ||
      old.color2 != color2;
}

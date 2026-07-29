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

  /// LES DEUX BLOBS DU PROTOTYPE, MESURÉS.
  ///
  /// S120 — le fond ne ressemblait pas au proto, et ce n'était pas une
  /// impression. Relevé dans `rivalaClaudeDesign4.0/Rivala App V3.dc.html`,
  /// sur l'écran lui-même (pas dans la doc) :
  ///
  ///   blob A  top:-130 left:-40  420×320
  ///           radial-gradient(ellipse, rgba(20,231,184,.10), transparent 68%)
  ///           filter: blur(38px)   animation: auroraA 16s
  ///   blob B  top:-90  right:-80  340×280
  ///           radial-gradient(ellipse, rgba(245,197,24,.06), transparent 68%)
  ///           filter: blur(38px)   animation: auroraB 21s
  ///
  /// Ce qu'on avait à la place : TROIS masses (un blob cyan que le proto
  /// n'a pas), le teal à 16 % au lieu de 10 %, l'or à 4 % au lieu de 6 %, un
  /// flou de 80 au lieu de 38, et des centres répartis sur toute la hauteur
  /// alors que les deux blobs du proto débordent par LE HAUT et laissent le
  /// bas de l'écran retomber dans l'ancre. D'où un lavis vert uniforme là où
  /// le proto donne un noir profond éclairé par le haut.
  ///
  /// Les ellipses sont peintes avec un vrai dégradé radial qui atteint
  /// transparent à 68 % du rayon — comme le CSS. Un cercle plein simplement
  /// flouté ne donne pas la même chute : il garde un cœur opaque et son bord
  /// s'étale, ce qui « fume » au lieu d'éclairer.
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.background,
    );

    // Dérive : ±40 px sur 390 de large (SPECS §10). Chaque blob suit SA
    // période — 16 s et 21 s, quasi-premières, donc le motif combiné ne se
    // répète qu'au bout de ~5 min. Les signes sont opposés : les deux masses
    // se croisent au lieu de glisser ensemble.
    final driftA = Offset(
      (phase2 - 0.5) * size.width * 0.10,
      (phase2 - 0.5) * size.height * 0.04,
    );
    final driftB = Offset(
      (0.5 - phase) * size.width * 0.09,
      (phase - 0.5) * size.height * 0.035,
    );

    // Respiration : « scale 1.1 » de la spec, sur le rayon.
    final scaleA = 1 + 0.10 * phase2;
    final scaleB = 1 + 0.10 * phase;

    // Géométrie relative à la largeur de référence du proto (390).
    final u = size.width / 390;

    final tealColor = color1 == null
        ? AppColors.primary
        : Color.lerp(AppColors.primary, color1, 0.6)!;
    // `color2` pilotait le blob cyan, qui disparaît. Il pilote désormais le
    // second blob : sur le hub d'un match, les deux masses portent donc les
    // deux clubs — ce que « Arena Wash » voulait dire depuis le début.
    final secondColor = color2 == null
        ? AppColors.goldBrand
        : Color.lerp(AppColors.goldBrand, color2, 0.6)!;

    // Le jour n'existe pas dans le proto (il est nocturne). On garde la
    // variante en la ramenant proportionnellement, sans inventer d'écart.
    final k = (isDay ? 0.55 : 1.0) * intensity;

    _blob(
      canvas,
      center: Offset(170 * u, 30 * u) + driftA,
      radius: Size(210 * u * scaleA, 160 * u * scaleA),
      color: tealColor.withValues(alpha: 0.10 * k),
    );
    _blob(
      canvas,
      center: Offset(size.width - 90 * u, 50 * u) + driftB,
      radius: Size(170 * u * scaleB, 140 * u * scaleB),
      color: secondColor.withValues(alpha: 0.06 * k),
    );
  }

  /// Une ellipse qui s'éteint à 68 % de son rayon, puis un voile de flou.
  void _blob(
    Canvas canvas, {
    required Offset center,
    required Size radius,
    required Color color,
  }) {
    final rect = Rect.fromCenter(
      center: center,
      width: radius.width * 2,
      height: radius.height * 2,
    );
    canvas.drawOval(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[color, color.withValues(alpha: 0)],
          stops: const <double>[0, 0.68],
        ).createShader(rect)
        // 38 px, la valeur du proto. Le dégradé fait déjà la chute ; ce flou
        // ne sert qu'à tuer le banding sur les grands aplats sombres.
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 38),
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

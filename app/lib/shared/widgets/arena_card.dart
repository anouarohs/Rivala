import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';
import 'package:rivala/shared/primitives/pressable.dart';

/// Rivala premium glass card — iOS 26 liquid glass aesthetic.
/// Three levels of depth via [level] param.
enum ArenaCardLevel {
  /// Subtle — cards on top of backgrounds
  subtle,

  /// Standard — default ArenaCard, modals
  standard,

  /// Heavy — BottomSheet, full-screen overlays
  heavy,
}

class ArenaCard extends StatelessWidget {
  const ArenaCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
    this.glowColor,
    this.height,
    this.width,
    this.onTap,
    this.margin,
    this.blur = 12.0,
    this.level = ArenaCardLevel.standard,
    this.borderRadius,
    this.enableEntryAnimation = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? glowColor;
  final double? height;
  final double? width;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final double blur;
  final ArenaCardLevel level;
  final double? borderRadius;
  final bool enableEntryAnimation;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ??
        switch (level) {
          ArenaCardLevel.subtle => 16.0,
          ArenaCardLevel.standard => 20.0,
          ArenaCardLevel.heavy => 24.0,
        };

    final bgOpacity = switch (level) {
      ArenaCardLevel.subtle => 0.55,
      ArenaCardLevel.standard => 0.72,
      ArenaCardLevel.heavy => 0.90,
    };

    // S119 — saturation du verre, mesurée sur le prototype v4 (SPECS §10 :
    // « blur(16-30px) saturate(1.5-1.7) »). C'est l'ingrédient qui manquait :
    // `ImageFilter.blur` seul délave tout ce qui passe derrière le verre, et
    // l'écran entier virait au gris-vert malgré des assets corrects.
    final saturate = switch (level) {
      ArenaCardLevel.subtle => 1.4,
      ArenaCardLevel.standard => 1.5,
      ArenaCardLevel.heavy => 1.6,
    };

    final borderWidth = switch (level) {
      ArenaCardLevel.subtle => 1.0,
      ArenaCardLevel.standard => 1.0,
      ArenaCardLevel.heavy => 1.0,
    };

    // S100 Floodlight Material — when no explicit borderColor is given,
    // the flat white-alpha stroke is replaced by the signature 1px
    // teal→cyan→transparent gradient border (painted below). Callers
    // that pass a semantic border (gold/live/division) keep it solid.
    final useSignatureBorder = borderColor == null;
    final effectiveBorder = borderColor ?? Colors.white.withValues(alpha: 0.07);
    final effectiveGlow = glowColor;

    final Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: V4Glass.filter(blurPx: blur * 2, saturate: saturate),
        child: Stack(
          children: [
            Container(
              padding: padding,
              decoration: BoxDecoration(
                // La teinte réellement peinte par le prototype est
                // `rgba(13,24,34,α)` — plus froide et plus bleue que
                // `surface2` (#0C1620), ce qui suffisait à faire dériver
                // toutes les cartes vers le vert.
                color: const Color(0xFF0D1822).withValues(alpha: bgOpacity),
                borderRadius: BorderRadius.circular(radius),
                border: useSignatureBorder
                    ? null
                    : Border.all(
                        color: effectiveBorder,
                        width: borderWidth,
                      ),
                // Liquid glass effect — multi-stop gradient simulating
                // light refraction through frosted glass (v1/v2 aesthetic).
                // Subtle enough to not distract, premium enough to feel iOS 26.
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(
                        alpha: level == ArenaCardLevel.heavy ? 0.06 : 0.04),
                    Colors.white.withValues(alpha: 0.02),
                    Colors.transparent,
                    Colors.transparent,
                    AppColors.primary.withValues(
                        alpha: level == ArenaCardLevel.heavy ? 0.03 : 0.01),
                  ],
                  stops: const [0.0, 0.15, 0.4, 0.8, 1.0],
                ),
              ),
              child: child,
            ),
            // S100 — signature 1px gradient border (Floodlight Material):
            // teal top-left → cyan → transparent, replacing the flat
            // white-alpha stroke that read "generic dark dashboard".
            if (useSignatureBorder)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _FloodlightBorderPainter(
                      radius: radius,
                      strokeWidth: borderWidth,
                    ),
                  ),
                ),
              ),
            // D1.014 — Specular top-edge highlight. A soft diagonal
            // streak that catches the eye like a real glass card under
            // overhead light. Pure decoration  IgnorePointer + 16px
            // tall  no layout cost beyond the additional Stack child.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 16,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(radius),
                      topRight: Radius.circular(radius),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        Colors.white.withValues(
                          alpha: level == ArenaCardLevel.heavy ? 0.16 : 0.10,
                        ),
                        Colors.white.withValues(alpha: 0.04),
                        Colors.transparent,
                      ],
                      stops: const <double>[0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
            ),
            // S119 — `inset 0 1px 0 rgba(255,255,255,.08-.16)` du prototype.
            // Un TRAIT net d'1px, pas un dégradé : c'est lui qui donne
            // l'arête « verre taillé ». Le dégradé au-dessus reste (il fait
            // la nappe de lumière), le trait fait le bord.
            Positioned(
              top: 0,
              left: radius * 0.5,
              right: radius * 0.5,
              height: 1,
              child: IgnorePointer(
                child: ColoredBox(
                  color: Colors.white.withValues(
                    alpha: level == ArenaCardLevel.heavy ? 0.16 : 0.10,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    Widget container = Container(
      margin: margin,
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          if (effectiveGlow != null)
            BoxShadow(
              color: effectiveGlow,
              blurRadius: 24,
              spreadRadius: -4,
            ),
          // Liquid glass depth — heavier cards float more
          BoxShadow(
            color: Colors.black
                .withValues(alpha: level == ArenaCardLevel.heavy ? 0.35 : 0.25),
            blurRadius: level == ArenaCardLevel.heavy ? 24 : 16,
            offset: Offset(0, level == ArenaCardLevel.heavy ? 8 : 4),
          ),
          // Subtle teal ambient for heavy cards (v1/v2 glow)
          if (level == ArenaCardLevel.heavy)
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 40,
              spreadRadius: -8,
            ),
        ],
      ),
      child: card,
    );

    if (onTap != null) {
      // S120 R6 — c'était un `GestureDetector` nu : la carte la plus montée
      // de l'app (24 fichiers l'utilisent avec un `onTap`) ne répondait RIEN
      // sous le doigt. SPECS §10 appelle ça le « press feedback universel »,
      // et « universel » est le mot : ce n'est pas un ornement de bouton,
      // c'est la réponse minimale qu'une interface doit au geste.
      //
      // Pas de haptique ici : une carte se parcourt en liste, et vibrer à
      // chaque tap devient un bourdonnement. Le haptique reste aux gestes
      // qui engagent quelque chose.
      container = Pressable(onTap: onTap, child: container);
    }

    if (enableEntryAnimation) {
      // S102 #17 — entry motion from the token system (Kowalski entry
      // curve, never ease-in), not ad-hoc milliseconds.
      final tokens = RivalaTokens.of(context);
      return container.animate().fadeIn(duration: tokens.enter).slideY(
            begin: 0.04,
            end: 0,
            duration: tokens.enter,
            curve: tokens.curveEnter,
          );
    }
    return container;
  }
}

/// S100 Floodlight Material — 1px gradient border stroke.
/// Teal at the lit top-left corner fading through cyan to nothing by
/// ~60% of the diagonal, with a whisper of white catching the bottom-
/// right edge. Single drawRRect with a shader: zero layout cost.
class _FloodlightBorderPainter extends CustomPainter {
  const _FloodlightBorderPainter({
    required this.radius,
    required this.strokeWidth,
  });

  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.primary.withValues(alpha: 0.45),
          AppColors.accent.withValues(alpha: 0.14),
          Colors.white.withValues(alpha: 0.04),
          Colors.white.withValues(alpha: 0.09),
        ],
        stops: const [0.0, 0.35, 0.65, 1.0],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(strokeWidth / 2),
        Radius.circular(radius - strokeWidth / 2),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _FloodlightBorderPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.strokeWidth != strokeWidth;
}

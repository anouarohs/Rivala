// v18 D2.011 — RivalaWordmark: Anton italic + linear-gradient text + glow.
//
// The brand wordmark "RIVALA" rendered in Anton font with a slight italic
// transform and a teal→cyan→white gradient mask. Used in splash, login,
// settings header, share cards. Replaces inlined `Text('RIVALA', ...)`
// patterns that scattered across the codebase.
//
// Two variants:
//   - default: gradient mask (#FFF → #14E7B8 → #1FD5FF), suits dark bg
//   - solid: single-color (white or accent), suits compact bars

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

class RivalaWordmark extends StatelessWidget {
  const RivalaWordmark({
    super.key,
    this.size = 32,
    this.solidColor,
    this.glow = true,
  });

  /// Font size in logical pixels.
  final double size;

  /// If non-null, renders as a single-color wordmark instead of the
  /// gradient mask. Useful in dense bars where contrast matters more
  /// than visual richness.
  final Color? solidColor;

  /// When true (default) adds a teal drop-shadow halo behind the text.
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final letterSpacing = -size * 0.04;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    Widget text = Transform(
      alignment: Alignment.center,
      transform: Matrix4.skewX(-0.10), // italic faux
      child: Text(
        'RIVALA',
        style: TextStyle(
          fontFamily: 'Anton',
          fontSize: size,
          fontWeight: FontWeight.w400,
          letterSpacing: letterSpacing,
          height: 1,
          color: solidColor ?? Colors.white,
          shadows: glow && !reduceMotion
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.40),
                    blurRadius: size * 0.5,
                  ).toShadow(),
                ]
              : null,
        ),
      ),
    );

    // Gradient mask only when no solidColor. The mask paints text with
    // the gradient so the text becomes the gradient itself.
    if (solidColor == null) {
      text = ShaderMask(
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            AppColors.primary,
            AppColors.accent,
          ],
          stops: [0, 0.6, 1],
        ).createShader(rect),
        blendMode: BlendMode.srcIn,
        child: text,
      );
    }

    return Semantics(
      label: 'Rivala',
      child: text,
    );
  }
}

extension on BoxShadow {
  Shadow toShadow() => Shadow(
        color: color,
        blurRadius: blurRadius,
        offset: offset,
      );
}

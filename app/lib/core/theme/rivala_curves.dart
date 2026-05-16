import 'package:flutter/animation.dart';

/// D2.009 — Rivala motion curves.
///
/// Three semantic curves that map to the brand's three motion personalities.
/// Use these instead of Curves.* defaults to keep transitions cohesive.
///
///   - [bounce] : confirmation animations (R-Coin earn, mission complete,
///     wheel land). Slight overshoot communicates a positive event.
///   - [snap]   : sheet open/close, modal entry, error shake. Crisp,
///     decisive, no overshoot. Faster ease-out than easeOut.
///   - [flow]   : background reveals, parallax shifts, hero transitions.
///     Long buttery curve that doesn't draw attention to itself.
///
/// All curves are tuned for 220-450ms durations. Below 200ms the curve
/// barely matters; above 500ms perceived as sluggish.
class RivalaCurves {
  RivalaCurves._();

  /// Bouncy confirmation. Overshoot peak ~1.05.
  /// Pairs well with: 320ms scale tweens, coin particle gains.
  static const Curve bounce = Cubic(0.34, 1.56, 0.64, 1.0);

  /// Crisp snap, no overshoot. Steeper than easeOutCubic.
  /// Pairs well with: 220ms sheet slides, 280ms tab switches, error shakes.
  static const Curve snap = Cubic(0.22, 1.0, 0.36, 1.0);

  /// Buttery flow. Symmetric S-curve, slow start + slow end.
  /// Pairs well with: 380-450ms hero transitions, parallax tilts.
  static const Curve flow = Cubic(0.65, 0.0, 0.35, 1.0);

  // ── Standard durations (tuned per curve) ─────────────────────────────

  /// Default duration for [bounce] effects.
  static const Duration durationBounce = Duration(milliseconds: 320);

  /// Default duration for [snap] effects.
  static const Duration durationSnap = Duration(milliseconds: 220);

  /// Default duration for [flow] effects.
  static const Duration durationFlow = Duration(milliseconds: 380);
}

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/rivala_curves.dart';

/// S102 #17 — RivalaTokens: the design tokens as a ThemeExtension.
///
/// Motion values are the Kowalski set adopted by the signature kit
/// (docs/RIVALA_S100_SIGNATURE_KIT.md, "Tokens de motion") — plus the
/// three brand curves already canonized in [RivalaCurves]. Widgets read
/// them via `RivalaTokens.of(context)` so a screen never hardcodes a
/// magic `Duration(milliseconds: 300)` again, and tests can inject a
/// zero-motion variant.
///
/// THE FREQUENCY RULE (research, S100): actions done 100+×/day get NO
/// animation; rare moments (level-up, badge, promotion) get the full
/// [celebrate] budget + haptics. When in doubt, animate less.
@immutable
class RivalaTokens extends ThemeExtension<RivalaTokens> {
  const RivalaTokens({
    required this.feedback,
    required this.enter,
    required this.sheet,
    required this.celebrate,
    required this.curveEnter,
    required this.curveMove,
    required this.curveSheet,
    required this.pressScale,
    required this.stagger,
    required this.radiusChip,
    required this.radiusCard,
    required this.radiusSheet,
  });

  /// Button/press feedback. Kowalski: 100-160ms.
  final Duration feedback;

  /// Element entrances. Never ease-in; pair with [curveEnter].
  final Duration enter;

  /// Sheets/modals/drawers. Pair with [curveSheet].
  final Duration sheet;

  /// The rare-delight budget (level-up, promotion, badge unlock).
  final Duration celebrate;

  /// Entry easing — cubic-bezier(0.23, 1, 0.32, 1).
  final Curve curveEnter;

  /// On-screen movement — cubic-bezier(0.77, 0, 0.175, 1).
  final Curve curveMove;

  /// iOS-drawer easing — cubic-bezier(0.32, 0.72, 0, 1).
  final Curve curveSheet;

  /// Press-down scale (never scale from 0; enter from 0.95).
  final double pressScale;

  /// List/grid stagger step. Kowalski: 30-80ms.
  final Duration stagger;

  final double radiusChip;
  final double radiusCard;
  final double radiusSheet;

  /// The production token set.
  static const RivalaTokens standard = RivalaTokens(
    feedback: Duration(milliseconds: 140),
    enter: Duration(milliseconds: 240),
    sheet: Duration(milliseconds: 320),
    celebrate: Duration(milliseconds: 600),
    curveEnter: Cubic(0.23, 1, 0.32, 1),
    curveMove: Cubic(0.77, 0, 0.175, 1),
    curveSheet: Cubic(0.32, 0.72, 0, 1),
    pressScale: 0.97,
    stagger: Duration(milliseconds: 40),
    radiusChip: 12,
    radiusCard: 20,
    radiusSheet: 24,
  );

  /// Theme lookup with a safe fallback (screens rendered outside the
  /// app theme — tests, storybook — still get the standard set).
  static RivalaTokens of(BuildContext context) =>
      Theme.of(context).extension<RivalaTokens>() ?? standard;

  /// Convenience re-exports of the brand curves so call-sites need a
  /// single import.
  Curve get bounce => RivalaCurves.bounce;
  Curve get snap => RivalaCurves.snap;
  Curve get flow => RivalaCurves.flow;

  @override
  RivalaTokens copyWith({
    Duration? feedback,
    Duration? enter,
    Duration? sheet,
    Duration? celebrate,
    Curve? curveEnter,
    Curve? curveMove,
    Curve? curveSheet,
    double? pressScale,
    Duration? stagger,
    double? radiusChip,
    double? radiusCard,
    double? radiusSheet,
  }) {
    return RivalaTokens(
      feedback: feedback ?? this.feedback,
      enter: enter ?? this.enter,
      sheet: sheet ?? this.sheet,
      celebrate: celebrate ?? this.celebrate,
      curveEnter: curveEnter ?? this.curveEnter,
      curveMove: curveMove ?? this.curveMove,
      curveSheet: curveSheet ?? this.curveSheet,
      pressScale: pressScale ?? this.pressScale,
      stagger: stagger ?? this.stagger,
      radiusChip: radiusChip ?? this.radiusChip,
      radiusCard: radiusCard ?? this.radiusCard,
      radiusSheet: radiusSheet ?? this.radiusSheet,
    );
  }

  @override
  RivalaTokens lerp(covariant ThemeExtension<RivalaTokens>? other, double t) {
    if (other is! RivalaTokens) return this;
    // Durations/curves don't interpolate meaningfully — switch at midpoint;
    // the numeric radii lerp smoothly for theme transitions.
    final flip = t < 0.5 ? this : other;
    return RivalaTokens(
      feedback: flip.feedback,
      enter: flip.enter,
      sheet: flip.sheet,
      celebrate: flip.celebrate,
      curveEnter: flip.curveEnter,
      curveMove: flip.curveMove,
      curveSheet: flip.curveSheet,
      pressScale: flip.pressScale,
      stagger: flip.stagger,
      radiusChip: lerpDouble(radiusChip, other.radiusChip, t),
      radiusCard: lerpDouble(radiusCard, other.radiusCard, t),
      radiusSheet: lerpDouble(radiusSheet, other.radiusSheet, t),
    );
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

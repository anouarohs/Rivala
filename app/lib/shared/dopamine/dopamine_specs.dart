import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// S116 Passe 2 — the reward-loop motion values, in ONE place.
///
/// These are transcribed verbatim from the Claude Design V2 asset library
/// (section « Coin R » / « Rival Wheel »), which is the only part of that
/// deliverable that ships numbers rather than pictures. Before this file
/// each surface invented its own timing — the coin breathed at 2.4 s, the
/// halo pulsed at 1.5 s, the odometer rolled at 650 ms and the floating
/// reward flew 80 px — so the same "moment" felt different depending on
/// which screen you were on.
///
/// [RivalaTokens] stays the home of GENERAL motion (press feedback, entrances,
/// sheets). This file is only the dopamine loop: the coin, its reward, and
/// the wheel — the few places where the exact curve is the product.
///
/// Rule: nothing here is a magic number. If a value changes, it changes in
/// the design library first, then here, then nowhere else.
abstract final class DopamineSpecs {
  // ── Coin: tap ────────────────────────────────────────────────────────
  /// `scale .93 · 120ms · cubic-bezier(.3,1.6,.5,1)`
  ///
  /// The overshoot (1.6 control point) is what makes the coin feel struck
  /// rather than pressed — it rebounds past its resting size.
  static const Duration coinTap = Duration(milliseconds: 120);
  static const double coinTapScale = 0.93;
  static const Curve coinTapCurve = Cubic(0.3, 1.6, 0.5, 1);

  /// `shockwave .3 → 2.2 · 600ms` — the ring that leaves the coin on hit.
  static const Duration coinShockwave = Duration(milliseconds: 600);
  static const double coinShockFrom = 0.3;
  static const double coinShockTo = 2.2;

  // ── Coin: idle ───────────────────────────────────────────────────────
  /// `breathe 3.4s` — slow enough to read as alive, not as a loader.
  static const Duration coinBreathe = Duration(milliseconds: 3400);

  /// `halo glowPulse 2.6s · rgba(245,197,24,.22)` — deliberately NOT the
  /// same period as the breathe, so the two never lock into one beat.
  static const Duration haloPulse = Duration(milliseconds: 2600);
  static const Color haloColor = Color(0x38F5C518); // .22 alpha

  // ── Reward: the floating «+N» ────────────────────────────────────────
  /// `floatUp -72px · 900ms · #F5C518`
  static const Duration rewardFloat = Duration(milliseconds: 900);
  static const double rewardFloatDy = -72;
  static const Color rewardGold = Color(0xFFF5C518);

  // ── Odometer ─────────────────────────────────────────────────────────
  /// `colonne 0-9 · translateY(-d×20px) · .55s cubic-bezier(.2,.8,.2,1)`
  static const Duration odometerRoll = Duration(milliseconds: 550);
  static const Curve odometerCurve = Cubic(0.2, 0.8, 0.2, 1);

  // ── Wheel ────────────────────────────────────────────────────────────
  /// `rotation 360×5 + (360 − seg×45) · 4.2s cubic-bezier(.12,.8,.14,1)`
  ///
  /// ⚠️ The library's `seg×45` assumes 8 segments. The server declares
  /// NINE (`wheel_probability_table`, 0112), so the arc must be derived as
  /// `360 / segments.length` — see `wheel_segments.dart`. Only the timing
  /// and the curve are reusable as-is.
  static const Duration wheelSpin = Duration(milliseconds: 4200);
  static const Curve wheelSpinCurve = Cubic(0.12, 0.8, 0.14, 1);
  static const int wheelSpinTurns = 5;

  /// `pointer tick ±9° · .22s infinite pendant le spin`
  static const Duration wheelPointerTick = Duration(milliseconds: 220);
  static const double wheelPointerSwingDeg = 9;
}

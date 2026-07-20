import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/dopamine/dopamine_specs.dart';
import 'package:rivala/core/utils/number_format.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// S102 P1 — Coin odometer: the premium "number go up" moment.
///
/// Rolls from the PREVIOUS value to the new one (never 0→n on every
/// rebuild, the old CoinBalanceChip bug), in Archivo condensed-heavy
/// (Scoreboard Numerals). On an INCREASE it blooms a brief glow behind
/// the digits + fires a light haptic — the dopamine tick the research
/// (S101) called for, reserved for the rare gain moment, never spammed.
///
/// Formatting mirrors the call-site: [compact] uses NumberFormatRivala
/// .compactCoins ("12.5K"), else grouped thousands.
class CoinOdometer extends StatefulWidget {
  const CoinOdometer({
    required this.value,
    super.key,
    this.fontSize = 28,
    this.color,
    this.compact = false,
    this.haptics = true,
    // S116 Passe 2 — design spec: .55s cubic-bezier(.2,.8,.2,1).
    this.duration = DopamineSpecs.odometerRoll,
  });

  final int value;
  final double fontSize;
  final Color? color;
  final bool compact;
  final bool haptics;
  final Duration duration;

  @override
  State<CoinOdometer> createState() => _CoinOdometerState();
}

class _CoinOdometerState extends State<CoinOdometer> {
  late int _from = widget.value;
  late int _to = widget.value;
  double _bloom = 0;

  @override
  void didUpdateWidget(covariant CoinOdometer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _to) {
      final increased = widget.value > _to;
      setState(() {
        _from = _to;
        _to = widget.value;
      });
      if (increased) {
        if (widget.haptics) {
          unawaited(HapticFeedback.lightImpact());
        }
        _pulseBloom();
      }
    }
  }

  Future<void> _pulseBloom() async {
    if (!mounted) return;
    setState(() => _bloom = 1);
    await Future<void>.delayed(const Duration(milliseconds: 480));
    if (mounted) setState(() => _bloom = 0);
  }

  String _fmt(int v) => widget.compact
      ? NumberFormatRivala.compactCoins(v)
      : NumberFormatRivala.thousands(v);

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.foreground;
    return TweenAnimationBuilder<double>(
      // Drives the digit roll from _from → _to. Keyed on the target so a
      // fresh tween starts from the last-shown value on every change.
      key: ValueKey<int>(_to),
      tween: Tween<double>(begin: _from.toDouble(), end: _to.toDouble()),
      duration: widget.duration,
      curve: DopamineSpecs.odometerCurve,
      builder: (context, animated, _) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            boxShadow: _bloom > 0
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.45 * _bloom),
                      blurRadius: 18 * _bloom,
                      spreadRadius: 1,
                    ),
                  ]
                : const [],
          ),
          child: Text(
            _fmt(animated.round()),
            style: BrandTypography.speed(
              fontSize: widget.fontSize,
              color: color,
            ),
          ),
        );
      },
    );
  }
}

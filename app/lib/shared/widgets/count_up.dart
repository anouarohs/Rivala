import 'package:flutter/material.dart';

/// Animated integer counter — drives a dopamine-grade transition between
/// the previous value and the new one whenever the parent rebuilds with
/// a different [value].
///
/// Shipped in v18.0.16 per the inspiration brief (directive #4: counter
/// micro-animations on stat tiles). Wraps the standard
/// [TweenAnimationBuilder] with sensible defaults aligned to the 2026
/// premium consensus (200-400ms range for feedback animations).
///
/// Usage:
///   CountUp(value: profile.followers, style: yourTextStyle)
///
/// For currency/big numbers, pair with the [formatter] callback:
///   CountUp(
///     value: balance,
///     formatter: NumberFormatRivala.compactCoins,
///     style: BrandTypography.mono(...),
///   )
class CountUp extends StatefulWidget {
  const CountUp({
    super.key,
    required this.value,
    this.style,
    this.formatter,
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeOutCubic,
    this.textAlign,
  });

  /// The target integer to animate to. When [value] changes, the widget
  /// tweens from the previous value to the new one.
  final int value;

  /// Optional text style applied to the rendered counter.
  final TextStyle? style;

  /// Optional formatter (e.g. compact "1.2K" or "1 234"). Defaults to
  /// `toString()` when null.
  final String Function(int)? formatter;

  /// Tween duration. Defaults to 600ms (slow enough to register, fast
  /// enough to not feel laggy).
  final Duration duration;

  /// Tween curve. Defaults to easeOutCubic for a natural deceleration.
  final Curve curve;

  /// Optional text alignment (passed through to the underlying [Text]).
  final TextAlign? textAlign;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> {
  late int _previousValue;

  @override
  void initState() {
    super.initState();
    _previousValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant CountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      // Capture the value the previous build settled on as the new tween
      // start. This makes consecutive updates compose naturally
      // (e.g. +10 then +25 doesn't double-animate from 0).
      _previousValue = oldWidget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: _previousValue, end: widget.value),
      duration: widget.duration,
      curve: widget.curve,
      builder: (context, animated, _) {
        final text = widget.formatter?.call(animated) ?? animated.toString();
        return Text(text, style: widget.style, textAlign: widget.textAlign);
      },
    );
  }
}

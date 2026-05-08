import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class AnimatedCoinCounter extends StatelessWidget {
  const AnimatedCoinCounter({
    required this.from,
    required this.to,
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeOutCubic,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.gainColor = AppColors.primary,
    this.lossColor = AppColors.loss,
    this.neutralColor = AppColors.foreground,
    super.key,
  });

  final int from;
  final int to;
  final Duration duration;
  final Curve curve;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Color gainColor;
  final Color lossColor;
  final Color neutralColor;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = style ?? BrandTypography.monoLarge;
    final delta = to.compareTo(from);
    final peakColor = delta > 0
        ? gainColor
        : delta < 0
            ? lossColor
            : neutralColor;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: from.toDouble(), end: to.toDouble()),
      duration: duration,
      curve: curve,
      builder: (context, value, _) {
        final progress = from == to ? 1.0 : _progressFor(value);
        final color = Color.lerp(
          neutralColor,
          peakColor,
          (1 - (progress - 0.5).abs() * 2).clamp(0.0, 1.0),
        );

        return Text(
          '$prefix${_formatLatinInt(value.round())}$suffix',
          textDirection: TextDirection.ltr,
          style: effectiveStyle.copyWith(color: color),
        );
      },
    );
  }

  double _progressFor(double value) {
    final distance = (to - from).abs();
    if (distance == 0) return 1;
    return ((value - from).abs() / distance).clamp(0.0, 1.0);
  }

  String _formatLatinInt(int value) {
    final sign = value < 0 ? '-' : '';
    final digits = value.abs().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }

    return '$sign$buffer';
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.subLabel,
    this.color = AppColors.primary,
    this.icon,
    this.trend,
    this.glassLevel = ArenaCardLevel.subtle,
  });

  final String label;
  final String value;
  final String? subLabel;
  final Color color;
  final IconData? icon;
  final String? trend;
  final ArenaCardLevel glassLevel;

  @override
  Widget build(BuildContext context) {
    final valueParts = _StatValueParts.tryParse(value);
    final trendColor = _trendColor;
    final trendIcon = _trendIcon;

    return ArenaCard(
      level: glassLevel,
      padding: const EdgeInsets.all(16),
      borderColor: color.withValues(alpha: 0.25),
      enableEntryAnimation: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedForeground,
                  letterSpacing: 1.5,
                ),
              ),
              if (icon != null)
                Icon(icon, size: 14, color: color.withValues(alpha: 0.5)),
            ],
          ),
          const SizedBox(height: 12),
          if (valueParts != null)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: valueParts.numericValue),
              duration: 600.ms,
              builder: (context, val, child) {
                return Text(
                  valueParts.format(val),
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: color,
                    height: 1.0,
                  ),
                );
              },
            )
          else
            Text(
              value,
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.0,
              ),
            ),
          if (subLabel != null) ...[
            const SizedBox(height: 8),
            Text(
              subLabel!,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                color: AppColors.mutedForeground,
              ),
            ),
          ],
          if (trend != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  trendIcon,
                  size: 12,
                  color: trendColor,
                ),
                const SizedBox(width: 4),
                Text(
                  trend!,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: trendColor,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0);
  }

  Color get _trendColor {
    if (trend == null) {
      return AppColors.mutedForeground;
    }
    if (trend!.startsWith('+')) {
      return AppColors.profit;
    }
    if (trend!.startsWith('-')) {
      return AppColors.loss;
    }
    return AppColors.warning;
  }

  IconData get _trendIcon {
    if (trend == null) {
      return Icons.remove;
    }
    if (trend!.startsWith('+')) {
      return Icons.trending_up_rounded;
    }
    if (trend!.startsWith('-')) {
      return Icons.trending_down_rounded;
    }
    return Icons.trending_flat_rounded;
  }
}

class _StatValueParts {
  _StatValueParts({
    required this.prefix,
    required this.numericValue,
    required this.decimalCount,
    required this.suffix,
    required this.explicitPlus,
  });

  final String prefix;
  final double numericValue;
  final int decimalCount;
  final String suffix;
  final bool explicitPlus;

  static _StatValueParts? tryParse(String raw) {
    final match =
        RegExp(r'^(.*?)([-+]?\d+(?:\.\d+)?)(.*)$').firstMatch(raw.trim());
    if (match == null) {
      return null;
    }

    final prefix = match.group(1) ?? '';
    final numericString = match.group(2) ?? '';
    final suffix = match.group(3) ?? '';
    final numericValue = double.tryParse(numericString);
    if (numericValue == null) {
      return null;
    }

    final decimals =
        numericString.contains('.') ? numericString.split('.').last.length : 0;
    return _StatValueParts(
      prefix: prefix,
      numericValue: numericValue,
      decimalCount: decimals,
      suffix: suffix,
      explicitPlus: numericString.startsWith('+'),
    );
  }

  String format(double animatedValue) {
    final absoluteValue =
        numericValue.isNegative ? animatedValue.abs() : animatedValue;
    final sign = numericValue.isNegative
        ? '-'
        : (explicitPlus && absoluteValue > 0 ? '+' : '');
    final number = absoluteValue.toStringAsFixed(decimalCount);
    return '$prefix$sign$number$suffix';
  }
}


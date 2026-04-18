import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.subLabel,
    this.color = AppColors.primary,
    this.icon,
  });

  final String label;
  final String value;
  final String? subLabel;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // Extract numeric part for animation if possible
    final numericValue = double.tryParse(value.replaceAll(RegExp(r'[^0-9.]'), ''));
    final suffix = value.replaceAll(RegExp(r'[0-9.]'), '');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.25),
          width: 1.5,
        ),
      ),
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
                Icon(icon, size: 14, color: color.withOpacity(0.5)),
            ],
          ),
          const SizedBox(height: 12),
          if (numericValue != null)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: numericValue),
              duration: 600.ms,
              builder: (context, val, child) {
                final displayVal = val.toStringAsFixed(numericValue % 1 == 0 ? 0 : 1);
                return Text(
                  '$displayVal$suffix',
                  style: TextStyle(
                    fontFamily: 'SpaceGrotesk',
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
                fontFamily: 'SpaceGrotesk',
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
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0);
  }
}

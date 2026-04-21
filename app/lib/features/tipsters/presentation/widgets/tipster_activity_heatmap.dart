import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

class TipsterActivityHeatmap extends StatelessWidget {
  const TipsterActivityHeatmap({super.key});

  @override
  Widget build(BuildContext context) {
    // Simulated activity for 28 days
    final List<int> activity = [
      2, 1, 0, 3, 4, 1, 0,
      1, 2, 2, 0, 1, 3, 2,
      0, 1, 4, 2, 1, 0, 3,
      2, 1, 0, 1, 2, 4, 3,
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: activity.map((level) => _HeatmapSquare(level: level)).toList(),
    );
  }
}

class _HeatmapSquare extends StatelessWidget {
  const _HeatmapSquare({required this.level});
  final int level;

  @override
  Widget build(BuildContext context) {
    Color color;
    if (level == 0) {
      color = Colors.white.withValues(alpha: 0.05);
    } else if (level < 2) {
      color = AppColors.primary.withValues(alpha: 0.2);
    } else if (level < 4) {
      color = AppColors.primary.withValues(alpha: 0.5);
    } else {
      color = AppColors.primary;
    }

    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}


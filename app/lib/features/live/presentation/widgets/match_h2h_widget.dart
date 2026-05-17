import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/models/match_h2h.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class MatchH2HWidget extends StatelessWidget {
  const MatchH2HWidget({required this.h2h, super.key});
  final MatchH2H h2h;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Comparison Bars
        _ComparisonBar(
          label: 'VICTOIRES',
          leftValue: h2h.homeWins.toDouble(),
          rightValue: h2h.awayWins.toDouble(),
          leftColor: AppColors.primary,
          rightColor: AppColors.secondary,
        ),
        const SizedBox(height: 16),
        _ComparisonBar(
          label: 'BUTS MOYENS',
          leftValue: h2h.avgGoals,
          rightValue: 2.1, // Mock comparison
          leftColor: AppColors.primary,
          rightColor: AppColors.secondary,
        ),
        const SizedBox(height: 32),

        // 2. Last 5 History
        Text(
          'DERNIERS AFFRONTEMENTS',
          style: BrandTypography.mono(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: AppColors.mutedForeground,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: h2h.lastHistory
              .map((res) => _HistoryBubble(result: res))
              .toList(),
        ),
      ],
    );
  }
}

class _ComparisonBar extends StatelessWidget {
  const _ComparisonBar({
    required this.label,
    required this.leftValue,
    required this.rightValue,
    required this.leftColor,
    required this.rightColor,
  });

  final String label;
  final double leftValue;
  final double rightValue;
  final Color leftColor;
  final Color rightColor;

  @override
  Widget build(BuildContext context) {
    final total = leftValue + rightValue;
    final leftWidth = total == 0 ? 0.5 : leftValue / total;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
                leftValue
                    .toStringAsFixed(leftValue == leftValue.toInt() ? 0 : 1),
                style: BrandTypography.mono(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                )),
            Text(label,
                style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1)),
            Text(
                rightValue
                    .toStringAsFixed(rightValue == rightValue.toInt() ? 0 : 1),
                style: BrandTypography.mono(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                )),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 6,
          decoration: BoxDecoration(
              color: AppColors.surface3,
              borderRadius: BorderRadius.circular(3)),
          child: Row(
            children: [
              Expanded(
                flex: (leftWidth * 100).toInt(),
                child: Container(
                    decoration: BoxDecoration(
                        color: leftColor,
                        borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(3)))),
              ),
              Expanded(
                flex: ((1 - leftWidth) * 100).toInt(),
                child: Container(
                    decoration: BoxDecoration(
                        color: rightColor,
                        borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(3)))),
              ),
            ],
          ),
        ).animate().scaleX(
            duration: 800.ms,
            curve: Curves.easeOutCubic,
            alignment: Alignment.centerLeft),
      ],
    );
  }
}

class _HistoryBubble extends StatelessWidget {
  const _HistoryBubble({required this.result});
  final H2HResult result;

  @override
  Widget build(BuildContext context) {
    final color = switch (result) {
      H2HResult.win => AppColors.primary,
      H2HResult.draw => AppColors.mutedForeground,
      H2HResult.loss => AppColors.loss,
    };
    final label = switch (result) {
      H2HResult.win => 'V',
      H2HResult.draw => 'N',
      H2HResult.loss => 'D',
    };

    return Container(
      width: 28,
      height: 28,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.w900),
        ),
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack);
  }
}

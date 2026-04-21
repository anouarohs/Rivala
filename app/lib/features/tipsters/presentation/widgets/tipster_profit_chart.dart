import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/performance_utils.dart';
import 'dart:ui' as ui;

class TipsterProfitChart extends StatelessWidget {
  const TipsterProfitChart({
    super.key,
    required this.history,
  });

  final String history;

  @override
  Widget build(BuildContext context) {
    final spots = PerformanceUtils.generateProfitSpots(20);
    final minY = PerformanceUtils.getMinY(spots);
    final maxY = PerformanceUtils.getMaxY(spots);

    return AspectRatio(
      aspectRatio: 2.2,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: spots.length.toDouble() - 1,
          minY: minY,
          maxY: maxY,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.surface,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  return LineTooltipItem(
                    'PROFIT: ${spot.y.toStringAsFixed(0)}',
                    const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 10),
                    textDirection: ui.TextDirection.ltr,
                  );
                }).toList();
              },
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.2),
                    AppColors.primary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


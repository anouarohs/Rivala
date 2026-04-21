import 'package:fl_chart/fl_chart.dart';

/// Utilities for processing tipster performance data into visual structures.
class PerformanceUtils {
  /// Transforms a WLD history string (e.g. 'WWLWDW') into a list of profit FlSpot points.
  /// Each 'W' adds profit, 'L' subtracts, 'D' / others are neutral.
  static List<FlSpot> generateProfitSpots(String history, {double initialProfit = 0.0}) {
    final List<FlSpot> spots = [];
    double currentProfit = initialProfit;
    
    // Add starting point
    spots.add(FlSpot(0, currentProfit));

    for (int i = 0; i < history.length; i++) {
      final char = history[i].toUpperCase();
      if (char == 'W') {
        currentProfit += 15.0; // Simulated relative profit unit
      } else if (char == 'L') {
        currentProfit -= 10.0; // Simulated relative loss unit
      } else if (char == 'D') {
        currentProfit += 2.0; // Small gain for draw
      }
      spots.add(FlSpot((i + 1).toDouble(), currentProfit));
    }

    return spots;
  }

  /// Calculates the min/max values for chart scaling.
  static double getMinY(List<FlSpot> spots) {
    if (spots.isEmpty) return 0;
    final min = spots.map((e) => e.y).reduce((a, b) => a < b ? a : b);
    return min < 0 ? min - 10 : -10;
  }

  static double getMaxY(List<FlSpot> spots) {
    if (spots.isEmpty) return 100;
    final max = spots.map((e) => e.y).reduce((a, b) => a > b ? a : b);
    return max + 20;
  }
}


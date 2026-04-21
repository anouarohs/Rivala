import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';

class PerformanceUtils {
  /// Generates a list of FlSpot for the profit chart
  static List<FlSpot> generateProfitSpots(int count) {
    final random = math.Random();
    double current = 0;
    return List.generate(count, (index) {
      current += (random.nextDouble() * 20) - 8;
      return FlSpot(index.toDouble(), current);
    });
  }

  static double getMinY(List<FlSpot> spots) {
    if (spots.isEmpty) return 0;
    return spots.map((e) => e.y).reduce(math.min) - 5;
  }

  static double getMaxY(List<FlSpot> spots) {
    if (spots.isEmpty) return 0;
    return spots.map((e) => e.y).reduce(math.max) + 5;
  }

  static double calculateROI(double profit, double investment) {
    if (investment == 0) return 0;
    return (profit / investment) * 100;
  }
}


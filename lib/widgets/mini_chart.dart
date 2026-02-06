import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class MiniBarChart extends StatelessWidget {
  const MiniBarChart({super.key, required this.values, this.maxY});

  final List<double> values; // length 7 ideally
  final double? maxY;

  @override
  Widget build(BuildContext context) {
    final bars = <BarChartGroupData>[];
    for (var i = 0; i < values.length; i++) {
      bars.add(BarChartGroupData(x: i, barRods: [BarChartRodData(toY: values[i], width: 10, color: Colors.orangeAccent)]));
    }
    return SizedBox(
      height: 120,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(show: false),
          barGroups: bars,
        ),
      ),
    );
  }
}


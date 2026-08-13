import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';

class UsagePieChart extends StatelessWidget {
  final Map<String, int> data;
  const UsagePieChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    if (entries.isEmpty) return const SizedBox();

    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: entries.asMap().entries.map((e) {
            return PieChartSectionData(
              value: e.value.value.toDouble(),
              title: '${e.value.key} (${e.value.value}m)',
              color: AppColors.chartColors[e.key % AppColors.chartColors.length],
              radius: 60,
            );
          }).toList(),
        ),
      ),
    );
  }
}

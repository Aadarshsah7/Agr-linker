import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_colors.dart';
import '../data/mock_db.dart';

Widget buildEarningsChart(List<Map<String, dynamic>> data) {
  if (data.isEmpty) {
    return const Center(
      child: Text(
        'No earnings data yet',
        style: TextStyle(color: AppColors.s5, fontWeight: FontWeight.w600),
      ),
    );
  }

  return LineChart(
    LineChartData(
      lineBarsData: [
        LineChartBarData(
          spots: data
              .asMap()
              .entries
              .map(
                (e) => FlSpot(e.key.toDouble(), e.value['amount'].toDouble()),
              )
              .toList(),
          isCurved: true,
          color: AppColors.g3,
          barWidth: 2.5,
          belowBarData: BarAreaData(
            show: true,
            color: AppColors.g3.withAlpha(25),
          ),
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) =>
                FlDotCirclePainter(
                  radius: 4,
                  color: AppColors.g3,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                ),
          ),
        ),
      ],
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, _) {
              final index = v.toInt();
              if (index < 0 || index >= data.length) {
                return const SizedBox.shrink();
              }
              return Text(
                data[index]['month'],
                style: const TextStyle(fontSize: 10, color: AppColors.s6),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (v, _) => Text(
              'Rs.${v.toInt()}',
              style: const TextStyle(fontSize: 9, color: AppColors.s6),
            ),
          ),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      gridData: FlGridData(
        drawHorizontalLine: true,
        getDrawingHorizontalLine: (_) =>
            const FlLine(color: AppColors.s8, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
    ),
  );
}

Widget buildProvinceInventoryChart() {
  final bagmatiInventory = MockDB.products
      .where((p) => p['province'] == 'Bagmati')
      .fold<double>(0, (sum, p) => sum + ((p['stock'] as num).toDouble()));
  final madheshInventory = MockDB.products
      .where((p) => p['province'] == 'Madhesh')
      .fold<double>(0, (sum, p) => sum + ((p['stock'] as num).toDouble()));
  return BarChart(
    BarChartData(
      barGroups: [
        BarChartGroupData(
          x: 0,
          barRods: [
            BarChartRodData(
              toY: bagmatiInventory,
              color: AppColors.g3,
              width: 32,
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ),
        BarChartGroupData(
          x: 1,
          barRods: [
            BarChartRodData(
              toY: madheshInventory,
              color: AppColors.a1,
              width: 32,
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ),
      ],
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, _) => Text(
              v == 0 ? 'Bagmati' : 'Madhesh',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      gridData: const FlGridData(show: false),
    ),
  );
}

Widget buildOrdersPieChart() {
  final orders = MockDB.orders;
  final processing = orders
      .where((o) => o['status'] == 'Processing')
      .length
      .toDouble();
  final inTransit = orders
      .where((o) => o['status'] == 'In Transit')
      .length
      .toDouble();
  final delivered = orders
      .where((o) => o['status'] == 'Delivered')
      .length
      .toDouble();
  return PieChart(
    PieChartData(
      sections: [
        if (processing > 0)
          PieChartSectionData(
            value: processing,
            color: AppColors.a1,
            title: 'Processing',
            radius: 80,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        if (inTransit > 0)
          PieChartSectionData(
            value: inTransit,
            color: AppColors.b1,
            title: 'In Transit',
            radius: 80,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        if (delivered > 0)
          PieChartSectionData(
            value: delivered,
            color: AppColors.g3,
            title: 'Delivered',
            radius: 80,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
      ],
      centerSpaceRadius: 40,
      sectionsSpace: 2,
    ),
  );
}

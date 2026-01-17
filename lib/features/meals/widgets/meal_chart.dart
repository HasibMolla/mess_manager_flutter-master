import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/meal_entry_model.dart';

class MealChart extends StatelessWidget {
  final List<MealEntry> entries;

  const MealChart({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    // Sort entries by date
    final sortedEntries = List<MealEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));

    // Group entries by date
    final Map<DateTime, Map<String, double>> groupedData = {};
    for (final entry in sortedEntries) {
      final date = DateTime(entry.date.year, entry.date.month, entry.date.day);

      if (!groupedData.containsKey(date)) {
        groupedData[date] = {'breakfast': 0, 'lunch': 0, 'dinner': 0};
      }

      groupedData[date]!['breakfast'] =
          (groupedData[date]!['breakfast'] ?? 0) + entry.breakfast;
      groupedData[date]!['lunch'] =
          (groupedData[date]!['lunch'] ?? 0) + entry.lunch;
      groupedData[date]!['dinner'] =
          (groupedData[date]!['dinner'] ?? 0) + entry.dinner;
    }

    // Convert to chart data
    final List<DateTime> dates = groupedData.keys.toList()..sort();

    // Create bar chart data
    final List<BarChartGroupData> barGroups = [];

    for (int i = 0; i < dates.length; i++) {
      final date = dates[i];
      final data = groupedData[date]!;

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: data['breakfast']!,
              color: AppColors.breakfast,
              width: 16,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
            BarChartRodData(
              toY: data['lunch']!,
              color: AppColors.lunch,
              width: 16,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
            BarChartRodData(
              toY: data['dinner']!,
              color: AppColors.dinner,
              width: 16,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Meal Distribution',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
          
              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLegendItem('Breakfast', AppColors.breakfast),
                  const SizedBox(width: 16),
                  _buildLegendItem('Lunch', AppColors.lunch),
                  const SizedBox(width: 16),
                  _buildLegendItem('Dinner', AppColors.dinner),
                ],
              ),
              const SizedBox(height: 16),
          
              // Chart
              SizedBox(
                height: 200,
                child:
                    dates.isEmpty
                        ? const Center(
                          child: Text(
                            'No data available for chart',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                        : BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: null,
                            minY: 0,
                            groupsSpace: 12,
                            barTouchData: BarTouchData(
                              enabled: true,
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipItem: (
                                  group,
                                  groupIndex,
                                  rod,
                                  rodIndex,
                                ) {
                                  final date = dates[groupIndex];
                                  String mealType;
                                  switch (rodIndex) {
                                    case 0:
                                      mealType = 'Breakfast';
                                      break;
                                    case 1:
                                      mealType = 'Lunch';
                                      break;
                                    case 2:
                                      mealType = 'Dinner';
                                      break;
                                    default:
                                      mealType = 'Unknown';
                                  }
          
                                  return BarTooltipItem(
                                    '${Helpers.formatDateShort(date)}\n$mealType: ${rod.toY.toStringAsFixed(1)}',
                                    const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                },
                              ),
                            ),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    if (value.toInt() >= dates.length ||
                                        value.toInt() < 0) {
                                      return const SizedBox.shrink();
                                    }
                                    final date = dates[value.toInt()];
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      // lib/features/meals/widgets/meal_chart.dart (continued)
                                      child: Text(
                                        date.day.toString(),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    return Text(
                                      value.toInt().toString(),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  },
                                  reservedSize: 30,
                                ),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            gridData: FlGridData(
                              show: true,
                              horizontalInterval: 1,
                              getDrawingHorizontalLine: (value) {
                                return FlLine(
                                  color: Colors.grey.shade300,
                                  strokeWidth: 1,
                                  dashArray: [5, 5],
                                );
                              },
                              drawVerticalLine: false,
                            ),
                            borderData: FlBorderData(show: false),
                            barGroups: barGroups,
                          ),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

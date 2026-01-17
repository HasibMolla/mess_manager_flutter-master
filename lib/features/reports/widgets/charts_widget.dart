import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/deposit_model.dart';
import '../../../models/expense_model.dart';
import '../../../models/group_model.dart';
import '../../../models/meal_entry_model.dart';

class ChartsWidget {
  static Widget buildCategoryPieChart(
      Map<ExpenseCategory, double> expensesByCategory,
      ) {
    final List<PieChartSectionData> sections = [];
    final totalExpenses = expensesByCategory.values.fold<double>(
      0,
          (sum, amount) => sum + amount,
    );

    expensesByCategory.forEach((category, amount) {
      final percentage = (amount / totalExpenses) * 100;

      sections.add(
        PieChartSectionData(
          color: Helpers.getCategoryColor(category.name),
          value: amount,
          title: '${percentage.toStringAsFixed(1)}%',
          radius: 50,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    });

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Expenses by Category',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: PieChart(
                      PieChartData(
                        sections: sections,
                        centerSpaceRadius: 40,
                        sectionsSpace: 2,
                        pieTouchData: PieTouchData(
                          touchCallback: (
                              FlTouchEvent event,
                              pieTouchResponse,
                              ) {
                            // Handle touch events if needed
                          },
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildCategoryLegends(expensesByCategory),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static List<Widget> _buildCategoryLegends(
      Map<ExpenseCategory, double> expensesByCategory,
      ) {
    final List<Widget> legends = [];

    expensesByCategory.forEach((category, amount) {
      legends.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Helpers.getCategoryColor(category.name),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category.name.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                Helpers.formatCurrency(amount),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    });

    return legends;
  }

  static Widget buildDepositsBarChart(
      Map<String, double> depositsByUser,
      List<GroupMember> members,
      ) {
    final List<BarChartGroupData> barGroups = [];
    final List<String> userIds = depositsByUser.keys.toList();

    // Create mapping from userId to member name
    final Map<String, String> userNames = {};
    for (final member in members) {
      userNames[member.userId] = member.name;
    }

    for (int i = 0; i < userIds.length; i++) {
      final userId = userIds[i];
      final amount = depositsByUser[userId] ?? 0;

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: amount,
              color: Helpers.stringToColor(userNames[userId] ?? userId),
              width: 20,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Deposits by Member',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: depositsByUser.values.isEmpty ? 100 : null,
                  minY: 0,
                  groupsSpace: 12,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      //tooltipBgColor: Colors.blueGrey.shade700,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final userId = userIds[groupIndex];
                        final name = userNames[userId] ?? userId;

                        return BarTooltipItem(
                          '$name\n${Helpers.formatCurrency(rod.toY)}',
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
                          if (value.toInt() >= userIds.length ||
                              value.toInt() < 0) {
                            return const SizedBox.shrink();
                          }
                          final userId = userIds[value.toInt()];
                          final name = userNames[userId] ?? userId;

                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              Helpers.getInitials(name),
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
                            '৳${value.toInt()}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                        reservedSize: 40,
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
                    horizontalInterval: 100,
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
    );
  }

  static Widget buildMealsBarChart(
      Map<String, double> mealsByUser,
      List<GroupMember> members,
      double mealRate,
      ) {
    final List<BarChartGroupData> barGroups = [];
    final List<String> userIds = mealsByUser.keys.toList();

    // Create mapping from userId to member name
    final Map<String, String> userNames = {};
    for (final member in members) {
      userNames[member.userId] = member.name;
    }

    for (int i = 0; i < userIds.length; i++) {
      final userId = userIds[i];
      final mealCount = mealsByUser[userId] ?? 0;
     // final mealCost = mealCount * mealRate;

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: mealCount,
              color: AppColors.primary,
              width: 20,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Meals by Member',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: mealsByUser.values.isEmpty ? 10 : null,
                  minY: 0,
                  groupsSpace: 12,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      //tooltipBgColor: Colors.blueGrey.shade700,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final userId = userIds[groupIndex];
                        final name = userNames[userId] ?? userId;
                        final mealCount = rod.toY;
                        final mealCost = mealCount * mealRate;

                        return BarTooltipItem(
                          '$name\n${mealCount.toStringAsFixed(1)} meals\n${Helpers.formatCurrency(mealCost)}',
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
                          if (value.toInt() >= userIds.length ||
                              value.toInt() < 0) {
                            return const SizedBox.shrink();
                          }
                          final userId = userIds[value.toInt()];
                          final name = userNames[userId] ?? userId;

                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              Helpers.getInitials(name),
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
                    horizontalInterval: 5,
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
    );
  }

  static Widget buildUserMealDistributionChart(List<MealEntry> meals) {
    // Group meals by type
    double totalBreakfast = 0;
    double totalLunch = 0;
    double totalDinner = 0;

    for (final meal in meals) {
      totalBreakfast += meal.breakfast;
      totalLunch += meal.lunch;
      totalDinner += meal.dinner;
    }

    final totalMeals = totalBreakfast + totalLunch + totalDinner;

    // Handle empty data case
    if (totalMeals == 0) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: const Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Meal Distribution',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: Center(
                  child: Text(
                    'No meal data available',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Create pie chart sections
    final List<PieChartSectionData> sections = [
      PieChartSectionData(
        color: AppColors.breakfast,
        value: totalBreakfast,
        title: '${((totalBreakfast / totalMeals) * 100).toStringAsFixed(1)}%',
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: AppColors.lunch,
        value: totalLunch,
        title: '${((totalLunch / totalMeals) * 100).toStringAsFixed(1)}%',
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: AppColors.dinner,
        value: totalDinner,
        title: '${((totalDinner / totalMeals) * 100).toStringAsFixed(1)}%',
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Meal Distribution',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: PieChart(
                      PieChartData(
                        sections: sections,
                        centerSpaceRadius: 40,
                        sectionsSpace: 2,
                        pieTouchData: PieTouchData(
                          touchCallback: (
                              FlTouchEvent event,
                              pieTouchResponse,
                              ) {
                            // Handle touch events if needed
                          },
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMealTypeLegend(
                          'Breakfast',
                          totalBreakfast.toStringAsFixed(1),
                          AppColors.breakfast,
                        ),
                        const SizedBox(height: 8),
                        _buildMealTypeLegend(
                          'Lunch',
                          totalLunch.toStringAsFixed(1),
                          AppColors.lunch,
                        ),
                        const SizedBox(height: 8),
                        _buildMealTypeLegend(
                          'Dinner',
                          totalDinner.toStringAsFixed(1),
                          AppColors.dinner,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildMealTypeLegend(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        Text(
          '$value meals',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  static Widget buildUserDepositsTimelineChart(List<DepositModel> deposits) {
    // Sort deposits by date
    final sortedDeposits = List<DepositModel>.from(deposits)
      ..sort((a, b) => a.date.compareTo(b.date));

    // Create line chart spots
    final List<FlSpot> spots = [];
    double runningTotal = 0;

    for (int i = 0; i < sortedDeposits.length; i++) {
      final deposit = sortedDeposits[i];
      runningTotal += deposit.amount;
      spots.add(FlSpot(i.toDouble(), runningTotal));
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Deposits Timeline',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: spots.isEmpty
                  ? const Center(
                child: Text(
                  'No deposit data available',
                  style: TextStyle(color: Colors.grey),
                ),
              )
                  : LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppColors.success,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: AppColors.success,
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.success.withValues(alpha: 0.2),
                        gradient: LinearGradient(
                          colors: [
                            AppColors.success.withValues(alpha: 0.2),
                            AppColors.success.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= sortedDeposits.length ||
                              value.toInt() < 0) {
                            return const SizedBox.shrink();
                          }
                          final deposit = sortedDeposits[value.toInt()];

                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              Helpers.formatDateShort(deposit.date),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '\$${value.toInt()}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                        reservedSize: 40,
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
                    horizontalInterval: 100,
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:mass_manager/layout/BackgroundStyle.dart';
import 'package:mass_manager/layout/custom_app_bar.dart';
import '../cubit/expense_cubit.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/expense_model.dart';
import '../widgets/expense_list_item.dart';
import 'package:intl/intl.dart';

class ExpenseSummaryScreen extends StatefulWidget {
  const ExpenseSummaryScreen({super.key});

  @override
  State<ExpenseSummaryScreen> createState() => _ExpenseSummaryScreenState();
}

class _ExpenseSummaryScreenState extends State<ExpenseSummaryScreen> {
  late String _groupId;
  late DateTime _selectedMonth; // Current selected month
  ExpenseCategory? _selectedCategory;

  // Define a gradient background for the total expenses card
  final LinearGradient _totalGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6A5AE0), // Deep purple
      Color(0xFF8B80F8), // Lighter purple
    ],
  );

  @override
  void initState() {
    super.initState();
    // Initialize with current month
    _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _groupId = ModalRoute.of(context)?.settings.arguments as String;
    _loadExpenses();
  }

  void _loadExpenses() {
    // Calculate the start and end date based on the selected month
    final DateTime startDate = _selectedMonth;
    final DateTime endDate = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + 1,
      0, // Last day of the month
      23,
      59,
      59, // End of day
    );

    context.read<ExpenseCubit>().loadExpenses(
      _groupId,
      startDate: startDate,
      endDate: endDate,
      category: _selectedCategory,
    );
  }

  // Month selection method
  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDialog<DateTime>(
      context: context,
      builder: (BuildContext context) {
        return MonthPickerDialog(initialDate: _selectedMonth);
      },
    );

    if (picked != null && picked != _selectedMonth) {
      setState(() {
        _selectedMonth = picked;
      });
      _loadExpenses();
    }
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month - 1,
        1,
      );
    });
    _loadExpenses();
  }

  void _nextMonth() {
    final now = DateTime.now();
    final nextMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + 1,
      1,
    );

    // Don't allow selecting future months beyond current month
    if (nextMonth.year < now.year ||
        (nextMonth.year == now.year && nextMonth.month <= now.month)) {
      setState(() {
        _selectedMonth = nextMonth;
      });
      _loadExpenses();
    }
  }

  void _filterByCategory(ExpenseCategory? category) {
    setState(() {
      _selectedCategory = category;
    });
    _loadExpenses();
  }

  // Get a vibrant color for each category with better contrast
  Color getCategoryColor(String categoryName) {
    final Map<String, Color> colorMap = {
      'food': const Color(0xFFF87171), // Red
      'transport': const Color(0xFF60A5FA), // Blue
      'shopping': const Color(0xFFFBBF24), // Yellow
      'entertainment': const Color(0xFF34D399), // Green
      'utilities': const Color(0xFFA78BFA), // Purple
      'housing': const Color(0xFFF472B6), // Pink
      'health': const Color(0xFF2DD4BF), // Teal
      'education': const Color(0xFFFF9F1C), // Orange
      'other': const Color(0xFF9CA3AF), // Gray
    };

    return colorMap[categoryName.toLowerCase()] ??
        colorMap['other']!; // Default to 'other' if category not found
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar("Expenses"),
      body: BlocBuilder<ExpenseCubit, ExpenseState>(
        builder: (context, state) {
          if (state is ExpensesLoaded) {
            final expenses = state.expenses;
            final totalExpenses = state.totalExpenses;
            final expensesByCategory = state.expensesByCategory;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Stack(
                children: [
                  ScreenBackground(context),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Month selector card
                      Card(
                        elevation: 2,
                        shadowColor: Colors.black26,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left),
                                onPressed: _previousMonth,
                                tooltip: 'Previous Month',
                                color: AppColors.primary,
                              ),
                              GestureDetector(
                                onTap: () => _selectMonth(context),
                                child: Column(
                                  children: [
                                    Text(
                                      'Month',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      DateFormat(
                                        'MMMM yyyy',
                                      ).format(_selectedMonth),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.chevron_right),
                                onPressed: _nextMonth,
                                tooltip: 'Next Month',
                                color: AppColors.primary,
                                // Disable if we're at the current month
                                disabledColor: Colors.grey.shade300,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Card(
                        elevation: 4,
                        shadowColor: Colors.black38,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                            gradient: _totalGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total Expenses',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white70,
                                ),
                              ),
                              Text(
                                Helpers.formatCurrency(totalExpenses),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Category pie chart with improved visuals
                      if (expensesByCategory.isNotEmpty)
                        Card(
                          elevation: 2,
                          shadowColor: Colors.black26,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.pie_chart,
                                      color: AppColors.primary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Expenses by Category',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24),
                                SizedBox(
                                  height: 220,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: PieChart(
                                          PieChartData(
                                            sections: _buildPieChartSections(
                                              expensesByCategory,
                                              totalExpenses,
                                            ),
                                            centerSpaceRadius: 40,
                                            sectionsSpace: 2,
                                            borderData: FlBorderData(
                                              show: false,
                                            ),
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
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: _buildCategoryLegends(
                                            expensesByCategory,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),

                      // Category filter chips with improved styling
                      const Text(
                        'Filter by Category',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: _selectedCategory == null,
                            selectedColor: AppColors.primary.withValues(
                              alpha: 0.2,
                            ),
                            checkmarkColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color:
                                  _selectedCategory == null
                                      ? AppColors.primary
                                      : Colors.black87,
                              fontWeight:
                                  _selectedCategory == null
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color:
                                    _selectedCategory == null
                                        ? AppColors.primary
                                        : Colors.transparent,
                              ),
                            ),
                            onSelected: (selected) {
                              if (selected) {
                                _filterByCategory(null);
                              }
                            },
                          ),
                          ...ExpenseCategory.values.map((category) {
                            final catColor = getCategoryColor(category.name);
                            final isSelected = _selectedCategory == category;

                            return FilterChip(
                              label: Text(category.name.toUpperCase()),
                              selected: isSelected,
                              avatar: CircleAvatar(
                                backgroundColor: catColor.withValues(
                                  alpha: 0.8,
                                ),
                                radius: 10,
                                child: Icon(
                                  Helpers.getCategoryIcon(category.name),
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                              backgroundColor: Colors.white,
                              selectedColor: catColor.withValues(alpha: 0.2),
                              checkmarkColor: catColor,
                              labelStyle: TextStyle(
                                color: isSelected ? catColor : Colors.black87,
                                fontWeight:
                                    isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color:
                                      isSelected
                                          ? catColor
                                          : Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              onSelected: (selected) {
                                _filterByCategory(selected ? category : null);
                              },
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Expense list with section header
                      Row(
                        children: [
                          Icon(
                            Icons.receipt_long,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Expense List',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      expenses.isEmpty
                          ? Card(
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.receipt_long,
                                      color: Colors.grey.shade400,
                                      size: 48,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No expenses for this month',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: expenses.length,
                            itemBuilder: (context, index) {
                              final expense = expenses[index];
                              // Add alternating background colors for list items
                              final bgColor =
                                  index % 2 == 0
                                      ? Colors.white
                                      : Colors.grey.shade50;

                              return Card(
                                elevation: 1,
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                color: bgColor,
                                child: ExpenseListItem(
                                  expense: expense,
                                  onDelete: (expense) async {
                                    final confirm = await Helpers.showConfirmDialog(
                                      context,
                                      'Delete Expense',
                                      'Are you sure you want to delete this expense?',
                                    );

                                    if (confirm) {
                                      context
                                          .read<ExpenseCubit>()
                                          .deleteExpense(expense.id);
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                    ],
                  ),
                ],
              ),
            );
          }

          if (state is ExpenseLoading) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.analytics_outlined,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No expense data available',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(
    Map<ExpenseCategory, double> expensesByCategory,
    double totalExpenses,
  ) {
    final List<PieChartSectionData> sections = [];

    expensesByCategory.forEach((category, amount) {
      final percentage = (amount / totalExpenses) * 100;
      final catColor = getCategoryColor(category.name);

      sections.add(
        PieChartSectionData(
          color: catColor,
          value: amount,
          title: '${percentage.toStringAsFixed(0)}%',
          radius: 55,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [Shadow(color: Colors.black38, blurRadius: 2)],
          ),
          badgeWidget:
              percentage < 5
                  ? null
                  : Icon(
                    Helpers.getCategoryIcon(category.name),
                    size: 16,
                    color: Colors.white,
                  ),
          badgePositionPercentageOffset: 0.8,
        ),
      );
    });

    return sections;
  }

  List<Widget> _buildCategoryLegends(
    Map<ExpenseCategory, double> expensesByCategory,
  ) {
    final List<Widget> legends = [];

    // Sort categories by amount (highest first)
    final sortedCategories =
        expensesByCategory.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    for (var entry in sortedCategories) {
      final category = entry.key;
      final amount = entry.value;
      final catColor = getCategoryColor(category.name);

      legends.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: catColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
              Text(
                Helpers.formatCurrency(amount),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: catColor,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return legends;
  }
}

// Custom month picker dialog
class MonthPickerDialog extends StatefulWidget {
  final DateTime initialDate;

  const MonthPickerDialog({super.key, required this.initialDate});

  @override
  _MonthPickerDialogState createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<MonthPickerDialog> {
  late DateTime _selectedDate;
  late int _currentYear;
  final int _startYear = 2020;
  final int _endYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _currentYear = _selectedDate.year;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed:
                      _currentYear > _startYear
                          ? () {
                            setState(() {
                              _currentYear--;
                            });
                          }
                          : null,
                ),
                Text(
                  _currentYear.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed:
                      _currentYear < _endYear
                          ? () {
                            setState(() {
                              _currentYear++;
                            });
                          }
                          : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.5,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                final month = index + 1;
                final date = DateTime(_currentYear, month, 1);
                final isSelected =
                    _selectedDate.year == _currentYear &&
                    _selectedDate.month == month;
                final now = DateTime.now();
                final isDisabled = date.isAfter(
                  DateTime(now.year, now.month + 1, 0),
                );

                return Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: InkWell(
                    onTap:
                        isDisabled
                            ? null
                            : () {
                              setState(() {
                                _selectedDate = DateTime(
                                  _currentYear,
                                  month,
                                  1,
                                );
                              });
                              Navigator.of(context).pop(_selectedDate);
                            },
                    borderRadius: BorderRadius.circular(8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            isSelected ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(
                          color:
                              isSelected
                                  ? AppColors.primary
                                  : Colors.grey.shade300,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          DateFormat(
                            'MMM',
                          ).format(DateTime(_currentYear, month)),
                          style: TextStyle(
                            color:
                                isSelected
                                    ? Colors.white
                                    : isDisabled
                                    ? Colors.grey.shade400
                                    : Colors.black87,
                            fontWeight:
                                isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('CANCEL'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

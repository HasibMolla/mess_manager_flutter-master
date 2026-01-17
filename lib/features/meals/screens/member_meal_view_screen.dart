import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mass_manager/layout/BackgroundStyle.dart';
import '../../expenses/screens/expense_summary_screen.dart';
import '../cubit/meal_cubit.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/strings.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/meal_entry_model.dart';
import '../widgets/meal_chart.dart';
import '../widgets/meal_list_tile.dart'; // Ensure this is imported

class MemberMealViewScreen extends StatefulWidget {
  const MemberMealViewScreen({super.key});

  @override
  State<MemberMealViewScreen> createState() => _MemberMealViewScreenState();
}

class _MemberMealViewScreenState extends State<MemberMealViewScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  late TabController _tabController;

  late String _groupId;
  DateTime _selectedDate = DateTime.now();
  String? _userId;
  double _totalMeals = 0;
  double _totalCost = 0;

  bool _isTableView = false;

  @override
  void initState() {
    super.initState();
    _getUserId();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _isTableView = _tabController.index == 1;
      });
    });
  }

  Future<void> _getUserId() async {
    final user = _authService.currentUser;
    if (user != null) {
      setState(() {
        _userId = user.uid;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _groupId = ModalRoute.of(context)?.settings.arguments as String;
    _loadMealEntries();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMealEntries() async {
    if (_userId != null) {
      context.read<MealCubit>().loadUserMeals(
        _groupId,
        _userId!,
        startDate: DateTime(_selectedDate.year, _selectedDate.month, 1),
        endDate: DateTime(
          _selectedDate.year,
          _selectedDate.month + 1,
          0,
          23,
          59,
          59,
        ),
      );
    }
  }

  // Month selector using MonthPickerDialog
  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDialog<DateTime>(
      context: context,
      builder: (BuildContext context) {
        return MonthPickerDialog(initialDate: _selectedDate);
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadMealEntries();
    }
  }

  // // Navigate to previous month
  // void _previousMonth() {
  //   setState(() {
  //     _selectedDate = DateTime(
  //       _selectedDate.year,
  //       _selectedDate.month - 1,
  //       1,
  //     );
  //   });
  //   _loadMealEntries();
  // }
  //
  // // Navigate to next month but don't allow future months
  // void _nextMonth() {
  //   final now = DateTime.now();
  //   final nextMonth = DateTime(
  //     _selectedDate.year,
  //     _selectedDate.month + 1,
  //     1,
  //   );
  //
  //   // Don't allow selecting future months beyond current month
  //   if (nextMonth.year < now.year ||
  //       (nextMonth.year == now.year && nextMonth.month <= now.month)) {
  //     setState(() {
  //       _selectedDate = nextMonth;
  //     });
  //     _loadMealEntries();
  //   }
  // }

  void _calculateTotals(List<MealEntry> entries, double mealRate) {
    double totalMeals = 0;
    for (final entry in entries) {
      totalMeals += entry.totalMeals;
    }

    setState(() {
      _totalMeals = totalMeals;
      _totalCost = totalMeals * mealRate;
    });
  }

  // Get all days in the selected month
  List<DateTime> _getDaysInMonth() {
    final List<DateTime> days = [];
    final int daysInMonth =
        DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;

    for (int i = 1; i <= daysInMonth; i++) {
      days.add(DateTime(_selectedDate.year, _selectedDate.month, i));
    }

    return days;
  }

  // Get entry for a specific day
  MealEntry? _getEntryForDay(List<MealEntry> entries, DateTime day) {
    return entries.firstWhere(
          (entry) =>
      entry.date.year == day.year &&
          entry.date.month == day.month &&
          entry.date.day == day.day,
      orElse: () => MealEntry(
        id: '',
        groupId: _groupId,
        userId: _userId!,
        userName: '',
        date: day,
        breakfast: 0,
        lunch: 0,
        dinner: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('My Meals'),
        elevation: 0,
        // Add month selector and navigation buttons to AppBar
        actions: [
          // Month navigation and selection
          InkWell(
            onTap: () => _selectMonth(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                children: [
                  Text(
                    DateFormat('MMM yyyy').format(_selectedDate),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          tabs: const [Tab(text: 'Summary'), Tab(text: 'Table View')],
        ),
      ),
      body: Stack(
        children: [
          ScreenBackground(context),
          BlocConsumer<MealCubit, MealState>(
            listener: (context, state) {
              if (state is MealEntriesLoaded && state.mealRate != null) {
                _calculateTotals(state.entries, state.mealRate!.mealRate);
              }
            },
            builder: (context, state) {
              if (state is MealEntriesLoaded) {
                final entries = state.entries;
                final mealRate = state.mealRate;

                return TabBarView(
                  controller: _tabController,
                  children: [
                    // Summary Tab
                    _buildSummaryView(entries, mealRate),

                    // Table Tab
                    _buildTableView(entries, mealRate),
                  ],
                );
              }

              if (state is MealLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              return const Center(child: Text('No meal data available'));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryView(List<MealEntry> entries, dynamic mealRate) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary cards row
          _buildSummaryCards(mealRate),
          const SizedBox(height: 16),

          // Meal chart
          if (entries.isNotEmpty) MealChart(entries: entries),
          const SizedBox(height: 16),

          // Meal entries list
          _buildMealEntriesList(entries, mealRate),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(dynamic mealRate) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                title: AppStrings.totalMeals,
                value: _totalMeals.toStringAsFixed(1),
                color: AppColors.primary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatCard(
                title: 'Total Cost',
                value: Helpers.formatCurrency(_totalCost),
                color: AppColors.utilityCategory.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (mealRate != null)
          _buildStatCard(
            title: AppStrings.mealRate,
            value: Helpers.formatCurrency(mealRate.mealRate),
            color: Colors.green.withValues(alpha: 0.6),
            fullWidth: true,
          ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required Color color,
    bool fullWidth = false,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: fullWidth ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onPrimary,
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

  Widget _buildMealEntriesList(List<MealEntry> entries, dynamic mealRate) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Meal Entries',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            entries.isEmpty
                ? const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32.0),
                child: Column(
                  children: [
                    Icon(Icons.no_meals, size: 48, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No meal entries for this month',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
                : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return MealListTile(
                  entry: entry,
                  mealRate: mealRate?.mealRate ?? 0,
                  showUserName: false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableView(List<MealEntry> entries, dynamic mealRate) {
    final days = _getDaysInMonth();
    final mealRateValue = mealRate?.mealRate ?? 0.0;

    return Column(
      children: [
        const SizedBox(height: 5),
        Container(
          color: AppColors.secondary,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: const Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  'Date',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'B',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'L',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'D',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Center(
                  child: Text(
                    'Total',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Table rows
        Expanded(
          child: ListView.builder(
            itemCount: days.length,
            itemBuilder: (context, index) {
              final day = days[index];
              final entry = _getEntryForDay(entries, day);
              final isToday =
                  day.day == DateTime.now().day &&
                      day.month == DateTime.now().month &&
                      day.year == DateTime.now().year;
              final isWeekend =
                  day.weekday == DateTime.saturday ||
                      day.weekday == DateTime.sunday;

              return Container(
                color:
                isToday
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : (isWeekend
                    ? Colors.grey.withValues(alpha: 0.05)
                    : Colors.white),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              DateFormat('E, MMM d').format(day),
                              style: TextStyle(
                                fontWeight:
                                isToday
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: _buildMealCell(entry!.breakfast),
                            ),
                          ),
                          Expanded(
                            child: Center(child: _buildMealCell(entry.lunch)),
                          ),
                          Expanded(
                            child: Center(child: _buildMealCell(entry.dinner)),
                          ),
                          Expanded(
                            flex: 2,
                            child: Center(
                              child: Column(
                                children: [
                                  Text(
                                    entry.totalMeals.toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    Helpers.formatCurrency(
                                      entry.totalMeals * mealRateValue,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                  ],
                ),
              );
            },
          ),
        ),

        // Monthly summary footer
        Container(
          color: Colors.grey.shade100,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: Row(
            children: [
              const Expanded(
                flex: 2,
                child: Text(
                  'Monthly Total',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  '${_totalMeals.toStringAsFixed(1)} meals',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  Helpers.formatCurrency(_totalCost),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMealCell(double value) {
    if (value == 0) {
      return const Text('-');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color:
        value > 0
            ? AppColors.primary.withValues(alpha: 0.6)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        value.toString(),
        style: TextStyle(color: value > 0 ? AppColors.primary : Colors.black),
      ),
    );
  }
}
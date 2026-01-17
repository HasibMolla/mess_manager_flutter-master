// lib/features/reports/screens/analytics_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mass_manager/layout/BackgroundStyle.dart';
import '../cubit/report_cubit.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/strings.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../features/group/cubit/group_cubit.dart';
import '../../../models/group_model.dart';
import '../widgets/charts_widget.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  late TabController _tabController;

  late String _groupId;
  String? _userId;
  String? _selectedUserId;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  List<GroupMember> _members = [];
  bool _showPersonalReport = false;
  String _selectedMonth = DateFormat('MMMM yyyy').format(DateTime.now());
  List<String> _availableMonths = [];

  @override
  void initState() {
    super.initState();
    _getUserId();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabChange);
    _generateAvailableMonths();
  }

  void _generateAvailableMonths() {
    // Generate last 12 months
    final now = DateTime.now();
    _availableMonths = List.generate(12, (index) {
      final month = DateTime(now.year, now.month - index, 1);
      return DateFormat('MMMM yyyy').format(month);
    });
  }

  void _handleTabChange() {
    if (_tabController.index == 0) {
      setState(() {
        _showPersonalReport = false;
      });
      _loadGroupSummary();
    } else {
      setState(() {
        _showPersonalReport = true;
        // Make sure we have a selected user ID
        if (_selectedUserId == null && _userId != null) {
          _selectedUserId = _userId;
        }
      });

      // Load the user summary if we have a selected user
      if (_selectedUserId != null) {
        // Use a slight delay to ensure the state update has completed
        Future.delayed(Duration.zero, () {
          _loadUserSummary(_selectedUserId!);
        });
      }
    }
  }

  Future<void> _getUserId() async {
    final user = _authService.currentUser;
    if (user != null) {
      setState(() {
        _userId = user.uid;
        _selectedUserId =
            user.uid; // Set selectedUserId to current user by default
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _groupId = ModalRoute.of(context)?.settings.arguments as String;
    _loadGroupData();
    _loadGroupSummary();
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadGroupData() async {
    context.read<GroupCubit>().loadGroup(_groupId);
  }

  void _loadGroupSummary() {
    context.read<ReportCubit>().loadGroupSummary(
      _groupId,
      _startDate,
      _endDate,
    );
  }

  void _loadUserSummary(String userId) {
    context.read<ReportCubit>().loadUserSummary(
      _groupId,
      userId,
      _startDate,
      _endDate,
    );
  }

  void _selectMonth(String month) {
    setState(() {
      _selectedMonth = month;

      // Parse the selected month and set date range
      final date = DateFormat('MMMM yyyy').parse(month);
      _startDate = DateTime(date.year, date.month, 1);
      _endDate = DateTime(date.year, date.month + 1, 0); // Last day of month
    });

    if (_showPersonalReport && _selectedUserId != null) {
      _loadUserSummary(_selectedUserId!);
    } else {
      _loadGroupSummary();
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),

          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });

      if (_showPersonalReport && _selectedUserId != null) {
        _loadUserSummary(_selectedUserId!);
      } else {
        _loadGroupSummary();
      }
    }
  }

  void _onMemberSelected(String? userId) {
    if (userId != null) {
      setState(() {
        _selectedUserId = userId;
      });
      _loadUserSummary(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.analytics),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Theme.of(context).primaryColor,
          tabs: const [
            Tab(icon: Icon(Icons.group), text: 'Group Report'),
            Tab(icon: Icon(Icons.person), text: 'Personal Report'),
          ],
        ),
      ),
      body: Stack(
        children: [
          ScreenBackground(context),
          Column(
            children: [
              // Month selector
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monthly Analysis',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedMonth,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down),
                          iconSize: 24,
                          elevation: 16,
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          borderRadius: BorderRadius.circular(8.0),
                          items:
                              _availableMonths.map<DropdownMenuItem<String>>((
                                String value,
                              ) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                          onChanged: (String? value) {
                            if (value != null) {
                              _selectMonth(value);
                            }
                          },
                        ),
                      ),
                    ),

                    // Date range summary
                    Container(
                      margin: const EdgeInsets.only(top: 8.0),
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(color: Colors.blue.shade100),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${Helpers.formatDateShort(_startDate)} - ${Helpers.formatDateShort(_endDate)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _selectDateRange(context),
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: const Text('Custom'),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.all(0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Member selector for personal report
              if (_showPersonalReport)
                BlocBuilder<GroupCubit, GroupState>(
                  builder: (context, state) {
                    if (state is GroupLoaded) {
                      _members = state.group.members;

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        child: DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: 'Select Member',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.person),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 0,
                            ),
                          ),
                          value: _selectedUserId,
                          items:
                              _members.map((member) {
                                return DropdownMenuItem<String>(
                                  value: member.userId,
                                  child: Text(member.name),
                                );
                              }).toList(),
                          onChanged: _onMemberSelected,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

              // Report content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Group Report Tab
                    BlocBuilder<ReportCubit, ReportState>(
                      builder: (context, state) {
                        if (state is ReportLoaded) {
                          final summary = state.groupSummary;
                          return _buildGroupReport(summary);
                        } else if (state is ReportLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (state is ReportError) {
                          return _buildErrorWidget(state.message);
                        }
                        return const Center(
                          child: Text('No report data available'),
                        );
                      },
                    ),

                    // Personal Report Tab
                    BlocBuilder<ReportCubit, ReportState>(
                      builder: (context, state) {
                        if (_selectedUserId == null) {
                          return const Center(
                            child: Text(
                              'Please select a member to view their report',
                            ),
                          );
                        }

                        if (state is ReportLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (state is ReportError) {
                          return _buildErrorWidget(state.message);
                        } else if (state is UserReportLoaded) {
                          final summary = state.userSummary;
                          return _buildPersonalReport(summary);
                        } else {
                          // Using microtask to avoid build-time setState warnings
                          Future.microtask(() {
                            if (_selectedUserId != null) {
                              _loadUserSummary(_selectedUserId!);
                            }
                          });
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGroupReport(Map<String, dynamic> summary) {
    // Calculate total meals from mealsByUser
    double totalMeals = 0.0;
    if (summary['mealsByUser'] != null) {
      final mealsByUser = summary['mealsByUser'] as Map<String, dynamic>;
      totalMeals = mealsByUser.values.fold(
        0.0,
        (sum, value) => sum + (value as double),
      );
    }

    // Safe access to mealRate
    final mealRateValue = summary['mealRate']?.mealRate ?? 0.0;

    return RefreshIndicator(
      onRefresh: () async {
        _loadGroupSummary();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            _buildSummaryGrid([
              _buildSummaryCard(
                'Total Expenses',
                Helpers.formatCurrency(summary['totalExpenses'] ?? 0.0),
                AppColors.error,
                Icons.money_off,
              ),
              _buildSummaryCard(
                'Total Deposits',
                Helpers.formatCurrency(summary['totalDeposits'] ?? 0.0),
                AppColors.success,
                Icons.attach_money,
              ),
              _buildSummaryCard(
                'Total Meals',
                totalMeals.toStringAsFixed(1),
                AppColors.primary,
                Icons.restaurant,
              ),
              _buildSummaryCard(
                'Meal Rate',
                Helpers.formatCurrency(mealRateValue),
                AppColors.primary,
                Icons.food_bank,
              ),
            ]),

            // Balance card in a separate row
            Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: _buildSummaryCard(
                'Balance',
                Helpers.formatCurrency(summary['balance'] ?? 0.0),
                (summary['balance'] ?? 0) >= 0
                    ? AppColors.success
                    : AppColors.error,
                (summary['balance'] ?? 0) >= 0
                    ? Icons.trending_up
                    : Icons.trending_down,
              ),
            ),

            const SizedBox(height: 24),

            // Section title
            _buildSectionTitle('Expense Distribution'),

            // Expense by category chart
            if (summary['expensesByCategory'] != null)
              ChartsWidget.buildCategoryPieChart(summary['expensesByCategory']),

            const SizedBox(height: 24),

            // Section title
            _buildSectionTitle('Member Contributions'),

            // Deposits by user chart
            if (summary['depositsByUser'] != null)
              ChartsWidget.buildDepositsBarChart(
                summary['depositsByUser'],
                _members,
              ),

            const SizedBox(height: 24),

            // Section title
            _buildSectionTitle('Meals Consumption'),

            // Meals by user chart
            if (summary['mealsByUser'] != null)
              ChartsWidget.buildMealsBarChart(
                summary['mealsByUser'],
                _members,
                mealRateValue,
              ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalReport(Map<String, dynamic> summary) {
    return RefreshIndicator(
      onRefresh: () async {
        if (_selectedUserId != null) {
          _loadUserSummary(_selectedUserId!);
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            _buildSummaryGrid([
              _buildSummaryCard(
                'Total Meals',
                (summary['totalMeals'] ?? 0.0).toStringAsFixed(1),
                AppColors.primary,
                Icons.restaurant,
              ),
              _buildSummaryCard(
                'Meal Cost',
                Helpers.formatCurrency(summary['mealCost'] ?? 0.0),
                AppColors.error,
                Icons.money_off,
              ),
              _buildSummaryCard(
                'Total Deposits',
                Helpers.formatCurrency(summary['totalDeposits'] ?? 0.0),
                AppColors.success,
                Icons.attach_money,
              ),
              _buildSummaryCard(
                'Balance',
                Helpers.formatCurrency(summary['balance'] ?? 0.0),
                (summary['balance'] ?? 0) >= 0
                    ? AppColors.success
                    : AppColors.error,
                (summary['balance'] ?? 0) >= 0
                    ? Icons.trending_up
                    : Icons.trending_down,
              ),
            ]),

            const SizedBox(height: 24),

            // Section title
            _buildSectionTitle('Meal Distribution'),

            // Meal distribution chart
            if (summary['meals'] != null)
              ChartsWidget.buildUserMealDistributionChart(summary['meals']),

            const SizedBox(height: 24),

            // Section title
            _buildSectionTitle('Deposit History'),

            // Deposits timeline chart
            if (summary['deposits'] != null)
              ChartsWidget.buildUserDepositsTimelineChart(summary['deposits']),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(List<Widget> cards) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12.0,
      mainAxisSpacing: 12.0,
      childAspectRatio: 1.5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: cards,
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.9), color.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.7),
            blurRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha:0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed:
                  _showPersonalReport && _selectedUserId != null
                      ? () => _loadUserSummary(_selectedUserId!)
                      : _loadGroupSummary,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

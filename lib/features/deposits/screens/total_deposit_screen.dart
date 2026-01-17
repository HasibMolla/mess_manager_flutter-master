import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/deposit_cubit.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../features/group/cubit/group_cubit.dart';
import '../../../models/deposit_model.dart';
import '../../../models/group_model.dart';
import 'package:intl/intl.dart';

class TotalDepositScreen extends StatefulWidget {
  const TotalDepositScreen({super.key});

  @override
  State<TotalDepositScreen> createState() => _TotalDepositScreenState();
}

class _TotalDepositScreenState extends State<TotalDepositScreen> {
  late String _groupId;
  List<GroupMember> _members = [];
  Map<String, double> _memberTotalDeposits = {};

  // Current selected month and year
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    // Initialize with current month
    _selectedDate = DateTime(DateTime.now().year, DateTime.now().month);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _groupId = ModalRoute.of(context)?.settings.arguments as String;
    _loadGroupData();
    _loadDeposits();
  }

  Future<void> _loadGroupData() async {
    context.read<GroupCubit>().loadGroup(_groupId);
  }

  Future<void> _loadDeposits() async {
    // Calculate start and end dates based on selected month
    final startDate = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final endDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 0); // Last day of month

    context.read<DepositCubit>().loadDeposits(
      _groupId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  void _calculateMemberTotalDeposits(List<DepositModel> deposits) {
    _memberTotalDeposits = {};

    for (var deposit in deposits) {
      if (_memberTotalDeposits.containsKey(deposit.userId)) {
        _memberTotalDeposits[deposit.userId] =
            (_memberTotalDeposits[deposit.userId] ?? 0) + deposit.amount;
      } else {
        _memberTotalDeposits[deposit.userId] = deposit.amount;
      }
    }
  }

  // Navigate to previous month
  void _previousMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
    });
    _loadDeposits();
  }

  // Navigate to next month
  void _nextMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1);
    });
    _loadDeposits();
  }

  // Show month picker dialog
  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showMonthPicker(context);

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadDeposits();
    }
  }

  // Custom month picker
  Future<DateTime?> showMonthPicker(BuildContext context) async {
    final DateTime initialDate = _selectedDate;

    return showDialog<DateTime>(
      context: context,
      builder: (BuildContext context) {
        DateTime selectedDate = initialDate;

        return AlertDialog(
          title: const Text('Select Month'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: CalendarDatePicker(
              initialDate: initialDate,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              currentDate: DateTime.now(),
              onDateChanged: (DateTime value) {
                selectedDate = DateTime(value.year, value.month);
              },
              selectableDayPredicate: (DateTime day) {
                // Make only the first day of each month selectable
                return day.day == 1;
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(selectedDate),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // Format month and year
  String _formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Total Deposits'),
      ),
      body: BlocBuilder<GroupCubit, GroupState>(
        builder: (context, groupState) {
          if (groupState is GroupLoaded) {
            _members = groupState.group.members;

            return BlocBuilder<DepositCubit, DepositState>(
              builder: (context, depositState) {
                if (depositState is DepositsLoaded) {
                  final deposits = depositState.deposits;
                  final totalDeposits = depositState.totalDeposits;

                  // Calculate member totals
                  _calculateMemberTotalDeposits(deposits);

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Month selector card
                        Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Month',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.chevron_left),
                                      onPressed: _previousMonth,
                                      tooltip: 'Previous Month',
                                    ),
                                    GestureDetector(
                                      onTap: () => _selectMonth(context),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.calendar_month, size: 20),
                                          const SizedBox(width: 8),
                                          Text(
                                            _formatMonthYear(_selectedDate),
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
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Total deposits summary
                        Card(
                          color: AppColors.primary.withValues(alpha: .4),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Total Group Deposits',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      Helpers.formatCurrency(totalDeposits),
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.onPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                // Member count and average
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Members: ${_members.length}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      'Avg per member: ${Helpers.formatCurrency(
                                        _members.isEmpty ? 0 : totalDeposits / _members.length,
                                      )}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Member Deposits Breakdown
                        const Text(
                          'Member Deposits Breakdown',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Progress indicators for each member
                        Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: _members.isEmpty
                                ? const Center(
                              child: Text(
                                'No members in this group',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                                : Column(
                              children: _members.map((member) {
                                final memberTotal = _memberTotalDeposits[member.userId] ?? 0.0;
                                final contribution = totalDeposits > 0
                                    ? memberTotal / totalDeposits
                                    : 0.0;

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 16,
                                            backgroundColor: Helpers.stringToColor(member.name),
                                            child: Text(
                                              Helpers.getInitials(member.name),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              member.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            Helpers.formatCurrency(memberTotal),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(4),
                                              child: LinearProgressIndicator(
                                                value: contribution,
                                                backgroundColor: Colors.grey.shade200,
                                                color: Helpers.stringToColor(member.name),
                                                minHeight: 8,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${(contribution * 100).toStringAsFixed(1)}%',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Monthly Deposit Statistics
                        const Text(
                          'Monthly Statistics',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Monthly statistics card
                        Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildStatCard(
                                      'Highest Deposit',
                                      deposits.isEmpty
                                          ? 0.0
                                          : deposits
                                          .map((d) => d.amount)
                                          .reduce((a, b) => a > b ? a : b),
                                      Colors.green.shade300,
                                    ),
                                    _buildStatCard(
                                      'Lowest Deposit',
                                      deposits.isEmpty
                                          ? 0.0
                                          : deposits
                                          .map((d) => d.amount)
                                          .reduce((a, b) => a < b ? a : b),
                                      Colors.orange.shade300,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildStatCard(
                                      'Average Deposit',
                                      deposits.isEmpty
                                          ? 0.0
                                          : deposits.map((d) => d.amount).reduce((a, b) => a + b) /
                                          deposits.length,
                                      Colors.blue.shade300,
                                    ),
                                    _buildStatCard(
                                      'Total Transactions',
                                      deposits.length.toDouble(),
                                      Colors.purple.shade300,
                                      isCount: true,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (depositState is DepositLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                return const Center(child: Text('No deposit data available'));
              },
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildStatCard(String title, double value, Color color, {bool isCount = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isCount ? value.toInt().toString() : Helpers.formatCurrency(value),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
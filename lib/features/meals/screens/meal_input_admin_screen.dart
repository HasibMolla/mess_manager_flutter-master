import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/meal_cubit.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/strings.dart';
import '../../../core/utils/helpers.dart';
import '../../../features/group/cubit/group_cubit.dart';
import '../../../models/group_model.dart';
import '../../../models/meal_entry_model.dart';
import '../widgets/meal_chart.dart';
import '../widgets/meal_list_tile.dart';

class MealInputAdminScreen extends StatefulWidget {
  const MealInputAdminScreen({super.key});

  @override
  State<MealInputAdminScreen> createState() => _MealInputAdminScreenState();
}

class _MealInputAdminScreenState extends State<MealInputAdminScreen> {


  late String _groupId;
  DateTime _selectedDate = DateTime.now();
  String? _selectedMemberId;
  List<GroupMember> _members = [];

  final _breakfastController = TextEditingController();
  final _lunchController = TextEditingController();
  final _dinnerController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _breakfastController.dispose();
    _lunchController.dispose();
    _dinnerController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _groupId = ModalRoute.of(context)?.settings.arguments as String;
    _loadGroupData();
    _loadMealEntries();
  }

  Future<void> _loadGroupData() async {
    context.read<GroupCubit>().loadGroup(_groupId);
  }

  Future<void> _loadMealEntries() async {
    context.read<MealCubit>().loadGroupMeals(
      _groupId,
      startDate: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      ),
      endDate: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        23,
        59,
        59,
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadMealEntries();
    }
  }

  void _resetForm() {
    setState(() {
      _selectedMemberId = null;
      _breakfastController.text = '';
      _lunchController.text = '';
      _dinnerController.text = '';
      _noteController.text = '';
    });
  }

  Future<void> _saveMealEntry() async {
    if (_selectedMemberId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a member'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Validate inputs
    final breakfast = double.tryParse(_breakfastController.text) ?? 0;
    final lunch = double.tryParse(_lunchController.text) ?? 0;
    final dinner = double.tryParse(_dinnerController.text) ?? 0;

    if (breakfast == 0 && lunch == 0 && dinner == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter at least one meal count'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Find selected member
    final selectedMember = _members.firstWhere(
      (member) => member.userId == _selectedMemberId,
    );

    // Create meal entry
    final mealEntry = MealEntry(
      id: '',
      // Will be set by Firestore
      groupId: _groupId,
      userId: selectedMember.userId,
      userName: selectedMember.name,
      date: _selectedDate,
      breakfast: breakfast,
      lunch: lunch,
      dinner: dinner,
      note: _noteController.text.isEmpty ? null : _noteController.text,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Save meal entry
    context.read<MealCubit>().addMealEntry(mealEntry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.addMeal),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
      body: BlocListener<MealCubit, MealState>(
        listener: (context, state) {
          if (state is MealSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Meal entry saved successfully'),
                backgroundColor: AppColors.success,
              ),
            );
            _resetForm();
            _loadMealEntries();
          } else if (state is MealError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date selector
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Selected Date',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          // lib/features/meals/screens/meal_input_admin_screen.dart (continued)
                          Text(
                            Helpers.formatDate(_selectedDate),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _selectDate(context),
                        icon: const Icon(Icons.calendar_today),
                        label: const Text('Change'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Member selector and meal input form
              BlocBuilder<GroupCubit, GroupState>(
                builder: (context, state) {
                  if (state is GroupLoaded) {
                    _members = state.group.members;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Add Meal Entry',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Member dropdown
                            DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                labelText: 'Select Member',
                                border: OutlineInputBorder(),
                              ),
                              value: _selectedMemberId,
                              items:
                                  _members.map((member) {
                                    return DropdownMenuItem<String>(
                                      value: member.userId,
                                      child: Text(member.name),
                                    );
                                  }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedMemberId = value;
                                });
                              },
                            ),
                            const SizedBox(height: 16),

                            // Meal inputs
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _breakfastController,
                                    decoration: const InputDecoration(
                                      labelText: AppStrings.breakfast,
                                      border: OutlineInputBorder(),
                                      prefixIcon: Icon(Icons.free_breakfast),
                                    ),
                                    keyboardType:
                                        TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    controller: _lunchController,
                                    decoration: const InputDecoration(
                                      labelText: AppStrings.lunch,
                                      border: OutlineInputBorder(),
                                      prefixIcon: Icon(Icons.lunch_dining),
                                    ),
                                    keyboardType:
                                        TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    controller: _dinnerController,
                                    decoration: const InputDecoration(
                                      labelText: AppStrings.dinner,
                                      border: OutlineInputBorder(),
                                      prefixIcon: Icon(Icons.dinner_dining),
                                    ),
                                    keyboardType:
                                        TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Note input
                            TextFormField(
                              controller: _noteController,
                              decoration: const InputDecoration(
                                labelText: AppStrings.note,
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.note),
                              ),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 16),

                            // Save button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _saveMealEntry,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                ),
                                child: const Text('Save Meal Entry'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return const Center(child: CircularProgressIndicator());
                },
              ),
              const SizedBox(height: 16),

              // Meal entries for the day
              BlocBuilder<MealCubit, MealState>(
                builder: (context, state) {
                  if (state is MealEntriesLoaded) {
                    final entries = state.entries;
                    final mealRate = state.mealRate;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Meal rate card
                        if (mealRate != null)
                          Card(
                            color: AppColors.primary.withValues(alpha: 0.6),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        AppStrings.mealRate,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        Helpers.formatCurrency(
                                          mealRate.mealRate,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.onPrimary,
                                        ),
                                      ),
                                    ],
                                  ),

                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text(
                                        AppStrings.totalMeals,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        mealRate.totalMeals.toStringAsFixed(1),
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),

                        // Meal chart
                        if (entries.isNotEmpty) MealChart(entries: entries),

                        const SizedBox(height: 16),

                        // Meal entries list
                        const Text(
                          'Meal Entries',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),

                        entries.isEmpty
                            ? const Card(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Center(
                                  child: Text(
                                    'No meal entries for this date',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              ),
                            )
                            // lib/features/meals/screens/meal_input_admin_screen.dart (continued)
                            : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: entries.length,
                              itemBuilder: (context, index) {
                                final entry = entries[index];

                                return MealListTile(
                                  entry: entry,
                                  mealRate: mealRate?.mealRate ?? 0,
                                  onDelete: () async {
                                    final confirm = await Helpers.showConfirmDialog(
                                      context,
                                      'Delete Meal Entry',
                                      'Are you sure you want to delete this meal entry?',
                                    );

                                    if (confirm) {
                                      context.read<MealCubit>().deleteMealEntry(
                                        entry.id,
                                      );
                                    }
                                  },
                                );
                              },
                            ),
                      ],
                    );
                  }

                  if (state is MealLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

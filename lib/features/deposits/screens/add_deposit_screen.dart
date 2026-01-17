import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/deposit_cubit.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/strings.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/validators.dart';
import '../../../features/group/cubit/group_cubit.dart';
import '../../../models/deposit_model.dart';
import '../../../models/group_model.dart';
import '../widgets/deposit_list_item.dart';

class AddDepositScreen extends StatefulWidget {
  const AddDepositScreen({super.key});

  @override
  State<AddDepositScreen> createState() => _AddDepositScreenState();
}

class _AddDepositScreenState extends State<AddDepositScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late String _groupId;
  DateTime _selectedDate = DateTime.now();
  String? _selectedMemberId;
  List<GroupMember> _members = [];
  Map<String, double> _memberTotalDeposits = {};

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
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
    context.read<DepositCubit>().loadDeposits(
      _groupId,
      startDate: DateTime.now().subtract(const Duration(days: 30)),
      endDate: DateTime.now(),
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
    }
  }

  void _resetForm() {
    setState(() {
      _selectedMemberId = null;
      _amountController.text = '';
      _noteController.text = '';
      _selectedDate = DateTime.now();
    });
  }

  Future<void> _saveDeposit() async {
    if (_formKey.currentState?.validate() ?? false) {
      try {
        if (_selectedMemberId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select a member'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }

        // Find selected member
        final selectedMember = _members.firstWhere(
          (member) => member.userId == _selectedMemberId,
        );

        // Create deposit
        final deposit = DepositModel(
          id: '',
          // Will be set by Firestore
          groupId: _groupId,
          userId: selectedMember.userId,
          userName: selectedMember.name,
          amount: double.parse(_amountController.text.trim()),
          date: _selectedDate,
          note:
              _noteController.text.isEmpty ? null : _noteController.text.trim(),
          createdAt: DateTime.now(),
        );

        // Save deposit
        context.read<DepositCubit>().addDeposit(deposit);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addDeposit)),
      body: BlocListener<DepositCubit, DepositState>(
        listener: (context, state) {
          if (state is DepositSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Deposit saved successfully'),
                backgroundColor: AppColors.success,
              ),
            );
            _resetForm();
            _loadDeposits();
          } else if (state is DepositError) {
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
              // Deposit form
              BlocBuilder<GroupCubit, GroupState>(
                builder: (context, state) {
                  if (state is GroupLoaded) {
                    _members = state.group.members;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Add Deposit',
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
                                  prefixIcon: Icon(Icons.person),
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

                              // Amount field
                              TextFormField(
                                controller: _amountController,
                                decoration: const InputDecoration(
                                  labelText: AppStrings.amount,
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.attach_money),
                                ),
                                keyboardType: TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                validator: Validators.validateAmount,
                                textInputAction: TextInputAction.next,
                              ),
                              const SizedBox(height: 16),

                              // Date picker
                              InkWell(
                                onTap: () => _selectDate(context),
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: AppStrings.date,
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.calendar_today),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(Helpers.formatDate(_selectedDate)),
                                      const Icon(Icons.arrow_drop_down),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Note field
                              TextFormField(
                                controller: _noteController,
                                decoration: const InputDecoration(
                                  labelText: AppStrings.note,
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.note),
                                ),
                                maxLines: 2,
                                textInputAction: TextInputAction.done,
                              ),
                              const SizedBox(height: 24),

                              // Save button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _saveDeposit,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                  ),
                                  child: const Text(AppStrings.save),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return const Center(child: CircularProgressIndicator());
                },
              ),
              const SizedBox(height: 24),

              // Recent deposits list
              const Text(
                'Recent Deposits',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              BlocBuilder<DepositCubit, DepositState>(
                builder: (context, state) {
                  if (state is DepositsLoaded) {
                    final deposits = state.deposits;
                    final totalDeposits = state.totalDeposits;

                    // Calculate member totals
                    _calculateMemberTotalDeposits(deposits);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Total deposits card
                        Card(
                          color: AppColors.success.withValues(alpha: 0.1),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Deposits',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  Helpers.formatCurrency(totalDeposits),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Member Total Deposits Section
                        const Text(
                          'Member Total Deposits',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),

                        Card(
                          elevation: 2,
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                color: AppColors.primary.withValues(alpha: 0.1),
                                child: Row(
                                  children: const [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        'Member',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'Total Amount',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_memberTotalDeposits.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Center(
                                    child: Text(
                                      'No deposit data available',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                )
                              else
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _members.length,
                                  itemBuilder: (context, index) {
                                    final member = _members[index];
                                    final total =
                                        _memberTotalDeposits[member.userId] ??
                                        0.0;

                                    return Container(
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Colors.grey.shade300,
                                            width: 0.5,
                                          ),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              flex: 3,
                                              child: Row(
                                                children: [
                                                  CircleAvatar(
                                                    radius: 16,
                                                    backgroundColor:
                                                        Helpers.stringToColor(
                                                          member.name,
                                                        ),
                                                    child: Text(
                                                      Helpers.getInitials(
                                                        member.name,
                                                      ),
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
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                Helpers.formatCurrency(total),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      total > 0
                                                          ? AppColors.success
                                                          : Colors.grey,
                                                ),
                                                textAlign: TextAlign.end,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Recent Deposits List Header
                        const Text(
                          'Recent Transactions',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Deposits list
                        deposits.isEmpty
                            ? const Card(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Center(
                                  child: Text(
                                    'No deposits found for this period',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              ),
                            )
                            : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: deposits.length,
                              itemBuilder: (context, index) {
                                final deposit = deposits[index];

                                return DepositListItem(
                                  deposit: deposit,
                                  onDelete: (deposit) async {
                                    final confirm = await Helpers.showConfirmDialog(
                                      context,
                                      'Delete Deposit',
                                      'Are you sure you want to delete this deposit?',
                                    );

                                    if (confirm) {
                                      context
                                          .read<DepositCubit>()
                                          .deleteDeposit(deposit.id);
                                    }
                                  },
                                );
                              },
                            ),
                      ],
                    );
                  }

                  if (state is DepositLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return const Center(child: Text('No deposit data available'));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mass_manager/layout/BackgroundStyle.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/services/qr_service.dart';
import '../cubit/group_cubit.dart';
import '../../../core/constants/colors.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/group_model.dart';
import '../../../routes/app_routes.dart';
import '../widgets/group_info_card.dart';

class GroupDashboardScreen extends StatefulWidget {
  const GroupDashboardScreen({super.key});

  @override
  State<GroupDashboardScreen> createState() => _GroupDashboardScreenState();
}

class _GroupDashboardScreenState extends State<GroupDashboardScreen> {
  final AuthService _authService = AuthService();
  String? _userId;
  String? _groupId;

  @override
  void initState() {
    super.initState();
    _getUserId();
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
    final groupId = ModalRoute
        .of(context)
        ?.settings
        .arguments as String?;
    if (groupId != null) {
      _groupId = groupId;
      context.read<GroupCubit>().loadGroup(groupId);
    }
  }

  void _navigateToMealInput(String groupId, bool isAdmin) {
    Navigator.pushNamed(
      context,
      isAdmin ? AppRoutes.mealInputAdmin : AppRoutes.memberMealView,
      arguments: groupId,
    );
  }

  void _navigateToMemberMealInput(String groupId, bool isAdmin) {
    Navigator.pushNamed(
      context,
      AppRoutes.memberMealView,
      arguments: groupId,
    );
  }

  void _navigateToExpenses(String groupId) {
    Navigator.pushNamed(
      context,
      AppRoutes.expenseSummary,
      arguments: groupId,
    );
  }

  void _navigateToAddExpenses(String groupId, bool isAdmin) {
    Navigator.pushNamed(
      context,
      AppRoutes.addExpense,
      arguments: groupId,
    );
  }

  void _navigateToDeposits(String groupId, bool isAdmin) {
    if (isAdmin) {
      Navigator.pushNamed(context, AppRoutes.addDeposit, arguments: groupId);
    }
  }

  void _navigateToTotalDeposits(String groupId,) {
    Navigator.pushNamed(context, AppRoutes.totalDeposit, arguments: groupId);
  }

  void _navigateToNotice(String groupId, bool isAdmin) {
    if (isAdmin) {
      Navigator.pushNamed(context, AppRoutes.notice, arguments: groupId);
    }
  }

  void _navigateToMembers(String groupId, bool isAdmin) {
    Navigator.pushNamed(
      context,
      AppRoutes.manageMembers,
      arguments: {'groupId': groupId, 'isAdmin': isAdmin},
    );
  }

  void _navigateToAnalytics(String groupId) {
    Navigator.pushNamed(context, AppRoutes.analytics, arguments: groupId);
  }

  void _showQrCode(BuildContext context, GroupModel group) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Group QR Code'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QrImageView(
                  data: group.id,
                  version: QrVersions.auto,
                  size: 200,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.all(20),
                ),
                const SizedBox(height: 16),
                Text(
                  'Group ID: ${group.id}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Share this QR code or Group ID with others to let them join your group.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: group.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Group ID copied to clipboard'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: const Text('Copy ID'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  QrService().shareQrCode(
                    data: group.id,
                    title: 'Join ${group.name} Mass Group',
                  );
                },
                child: const Text('Share'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: ScreenBackground(context)),
          BlocBuilder<GroupCubit, GroupState>(
            builder: (context, state) {
              if (state is GroupLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is GroupLoaded) {
                final group = state.group;
                final isAdmin = _userId != null && group.isAdmin(_userId!);

                return Scaffold(
                  backgroundColor: Colors.transparent,
                  appBar: AppBar(
                    backgroundColor: AppColors.primary,
                    title: Center(
                      child: Text(
                          group.name, style: const TextStyle(fontSize: 26)),
                    ),
                    automaticallyImplyLeading: false,
                    elevation: 0,
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.more_vert),
                        onPressed: () {
                          _showMoreOptions(context, group, isAdmin);
                        },
                      ),
                    ],
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(20),
                      ),
                    ),
                  ),
                  body: _buildDashboard(group, isAdmin),
                );
              } else if (state is GroupError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error,
                        color: AppColors.error,
                        size: 40,
                      ),
                      const SizedBox(height: 16),
                      Text(state.message),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Go Back"),
                      ),
                    ],
                  ),
                );
              }
              // Default state
              return const Center(child: Text('No group data available'));
            },
          ),
        ],
      ),
    );
  }

  void _showMoreOptions(BuildContext context, GroupModel group, bool isAdmin) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) =>
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.analytics,
                    color: AppColors.primary,
                  ),
                  title: const Text('Analytics'),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToAnalytics(group.id);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.receipt_long,
                    color: AppColors.primary,
                  ),
                  title: const Text('Expenses'),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToExpenses(group.id,);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.restaurant,
                    color: AppColors.primary,
                  ),
                  title: const Text('Meals'),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToMealInput(group.id, isAdmin);
                  },
                ),
                if (isAdmin)
                  ListTile(
                    leading: const Icon(
                      Icons.account_balance_wallet,
                      color: AppColors.primary,
                    ),
                    title: const Text('Deposits'),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToDeposits(group.id, isAdmin);
                    },
                  ),
              ],
            ),
          ),
    );
  }

  Widget _buildDashboard(GroupModel group, bool isAdmin) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GroupInfoCard(group: group, isAdmin: isAdmin),
          const SizedBox(height: 24),

          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          SizedBox(
            height: 130,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildQuickActionCard(
                  title: 'Members',
                  icon: Icons.people,
                  color: const Color(0xFF4A90E2), // Blue
                  onTap: () => _navigateToMembers(group.id, isAdmin),
                ),
                _buildQuickActionCard(
                  title: 'Expenses',
                  icon: Icons.receipt_long,
                  color: const Color(0xFFFF6B6B), // Red/Coral
                  onTap: () => _navigateToExpenses(group.id,),
                ),
                _buildQuickActionCard(
                  title: 'Meals',
                  icon: Icons.restaurant,
                  color: const Color(0xFF51CF66), // Green
                  onTap: () => _navigateToMemberMealInput(group.id, isAdmin),
                ),
                _buildQuickActionCard(
                  title: 'Analytics',
                  icon: Icons.analytics,
                  color: const Color(0xFF9C88FF), // Purple
                  onTap: () => _navigateToAnalytics(group.id),
                ),
                _buildQuickActionCard(
                  title: 'Deposits',
                  icon: Icons.account_balance_wallet,
                  color: const Color(0xFFFFB84D), // Orange/Amber
                  onTap: () => _navigateToTotalDeposits(group.id),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          if (isAdmin) _buildAdminSection(group),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Members',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Text(
                  'Total: ${group.members.length}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: group.members.length < 5 ? group.members.length : 5,
              itemBuilder: (context, index) {
                final member = group.members[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Helpers.stringToColor(member.name),
                    child: Text(
                      Helpers.getInitials(member.name),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(member.name),
                  subtitle: Text(
                    member.role == MemberRole.admin ? 'Admin' : 'Member',
                  ),
                  trailing: member.userId == _userId
                      ? const Chip(
                    label: Text('You'),
                    backgroundColor: AppColors.primary,
                    labelStyle: TextStyle(color: Colors.white),
                  )
                      : null,
                );
              },
            ),
          ),

          if (group.members.length > 5)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _navigateToMembers(group.id, isAdmin),
                child: const Text('View all members'),
              ),
            ),
          const SizedBox(height: 50,)
        ],
      ),
    );
  }

  Widget _buildAdminSection(GroupModel group) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Admin Tools',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildAdminActionButton(
                        title: 'Add Member',
                        icon: Icons.person_add,
                        onTap: () => _showQrCode(context, group),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildAdminActionButton(
                        title: 'Add Deposit',
                        icon: Icons.add_card,
                        onTap: () => _navigateToDeposits(group.id, true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildAdminActionButton(
                          title: 'Add Notice',
                          icon: Icons.campaign,
                          onTap: () => _navigateToNotice(group.id, true)
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildAdminActionButton(
                          title: 'Add Expenses',
                          icon: Icons.receipt_long,
                          onTap: () => _navigateToAddExpenses(group.id, true)
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildAdminActionButton(
                        title: 'Analysis',
                        icon: Icons.analytics,
                        onTap: () => _navigateToAnalytics(group.id),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildAdminActionButton(
                        title: 'Add Meals',
                        icon: Icons.restaurant,
                        onTap: () => _navigateToMealInput(group.id, true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdminActionButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color? backgroundColor,
    Color? iconColor,
    Color? textColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.primary.withValues(alpha: 0.05),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (iconColor ?? AppColors.primary).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: iconColor ?? AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: textColor ?? Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final Gradient gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        color.withValues(alpha: 0.8),
        color,
      ],
    );


    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 14),
      child: Card(
        elevation: 3,
        shadowColor: color.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: AppColors.backgroundDark,
                  blurRadius: 2,
                  offset: const Offset(0, 3),
                ),
              ],

              borderRadius: BorderRadius.circular(16),
              gradient: gradient,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Improved icon container with better shadow and contrast
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.background,
                          blurRadius: 8,
                          spreadRadius: 4,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      size: 34,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Improved text style with better contrast against the background
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          blurRadius: 2,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
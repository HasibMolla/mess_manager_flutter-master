import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mass_manager/layout/BackgroundStyle.dart';
import 'package:mass_manager/layout/custom_app_bar.dart';
import '../cubit/member_cubit.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/strings.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/group_model.dart';
import '../widgets/member_tile.dart';

class ManageMembersScreen extends StatefulWidget {
  const ManageMembersScreen({super.key});

  @override
  State<ManageMembersScreen> createState() => _ManageMembersScreenState();
}

class _ManageMembersScreenState extends State<ManageMembersScreen> {
  final AuthService _authService = AuthService();

  late String _groupId;
  late bool _isAdmin;
  String? _userId;
  String? _searchQuery;
  List<GroupMember> _filteredMembers = [];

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
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
    _groupId = args['groupId'] as String;
    _isAdmin = args['isAdmin'] as bool;
    _loadMembers();
  }

  void _loadMembers() {
    context.read<MemberCubit>().loadMembers(_groupId);
  }

  void _handleSearch(String query) {
    setState(() {
      _searchQuery = query.isEmpty ? null : query.toLowerCase();
    });
  }

  List<GroupMember> _filterMembers(List<GroupMember> members) {
    if (_searchQuery == null) {
      return members;
    }

    return members.where((member) {
      return member.name.toLowerCase().contains(_searchQuery!) ||
          member.email.toLowerCase().contains(_searchQuery!);
    }).toList();
  }

  void _handleRoleChange(String userId, MemberRole newRole) {
    context.read<MemberCubit>().updateMemberRole(_groupId, userId, newRole);
  }

  void _handleRemoveMember(String userId) async {
    final confirm = await Helpers.showConfirmDialog(
      context,
      'Remove Member',
      'Are you sure you want to remove this member from the group?',
    );

    if (confirm) {
      context.read<MemberCubit>().removeMember(_groupId, userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(AppStrings.members),
      body: Stack(
        children: [
          ScreenBackground(context),

          Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: AppStrings.search,
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                  ),
                  onChanged: _handleSearch,
                ),
              ),

              // Members list
              Expanded(
                child: BlocConsumer<MemberCubit, MemberState>(
                  listener: (context, state) {
                    if (state is MemberError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.message),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    } else if (state is MemberRoleUpdated) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Member role updated successfully'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    } else if (state is MemberRemoved) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Member removed successfully'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is MembersLoaded) {
                      final members = state.members;
                      _filteredMembers = _filterMembers(members);

                      return _filteredMembers.isEmpty
                          ? const Center(child: Text('No members found'))
                          : ListView.builder(
                            itemCount: _filteredMembers.length,
                            itemBuilder: (context, index) {
                              final member = _filteredMembers[index];
                              final isCurrentUser = member.userId == _userId;

                              return MemberTile(
                                member: member,
                                isAdmin: _isAdmin,
                                isCurrentUser: isCurrentUser,
                                onRoleChange:
                                    _isAdmin && !isCurrentUser
                                        ? (role) => _handleRoleChange(
                                          member.userId,
                                          role,
                                        )
                                        : null,
                                onRemove:
                                    _isAdmin && !isCurrentUser
                                        ? () =>
                                            _handleRemoveMember(member.userId)
                                        : null,
                              );
                            },
                          );
                    }

                    if (state is MemberLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    return const Center(
                      child: Text('No member data available'),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

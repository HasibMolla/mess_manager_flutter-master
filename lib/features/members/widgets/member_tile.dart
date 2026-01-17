import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/group_model.dart';

class MemberTile extends StatelessWidget {
  final GroupMember member;
  final bool isAdmin;
  final bool isCurrentUser;
  final Function(MemberRole)? onRoleChange;
  final VoidCallback? onRemove;

  const MemberTile({
    super.key,
    required this.member,
    required this.isAdmin,
    required this.isCurrentUser,
    this.onRoleChange,
    this.onRemove,
  });

  // lib/features/members/widgets/member_tile.dart (continued)
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Helpers.stringToColor(member.name),
          child: Text(
            Helpers.getInitials(member.name),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          member.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(member.email),
            const SizedBox(height: 4),
            Text(
              'Joined: ${Helpers.formatDate(member.joinedAt)}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Role chip
            Chip(
              label: Text(
                member.role == MemberRole.admin ? 'Admin' : 'Member',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              backgroundColor:
                  member.role == MemberRole.admin
                      ? AppColors.primary
                      : Colors.grey,
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),

            // "You" indicator for current user
            if (isCurrentUser) ...[
              const SizedBox(width: 8),
              const Chip(
                label: Text(
                  'You',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: AppColors.secondary,
                padding: EdgeInsets.zero,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],

            // Role change and remove options for admins
            if (isAdmin && !isCurrentUser && onRoleChange != null) ...[
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'change_role') {
                    _showRoleChangeDialog(context);
                  } else if (value == 'remove') {
                    onRemove?.call();
                  }
                },
                itemBuilder:
                    (context) => [
                      const PopupMenuItem(
                        value: 'change_role',
                        child: Row(
                          children: [
                            Icon(Icons.swap_horiz),
                            SizedBox(width: 8),
                            Text('Change Role'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'remove',
                        child: Row(
                          children: [
                            Icon(Icons.person_remove, color: AppColors.error),
                            SizedBox(width: 8),
                            Text(
                              'Remove',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                    ],
              ),
            ],
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  void _showRoleChangeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Change Role'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Change ${member.name}\'s role to:'),
                const SizedBox(height: 16),

                // Admin role option
                ListTile(
                  title: const Text('Admin'),
                  subtitle: const Text(
                    'Can manage group, members, and all entries',
                  ),
                  leading: const Icon(
                    Icons.admin_panel_settings,
                    color: AppColors.primary,
                  ),
                  selected: member.role == MemberRole.admin,
                  onTap: () {
                    Navigator.pop(context);
                    onRoleChange?.call(MemberRole.admin);
                  },
                ),

                // Member role option
                ListTile(
                  title: const Text('Member'),
                  subtitle: const Text(
                    'Can view group data and their own entries',
                  ),
                  leading: const Icon(Icons.person, color: Colors.grey),
                  selected: member.role == MemberRole.member,
                  onTap: () {
                    Navigator.pop(context);
                    onRoleChange?.call(MemberRole.member);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../layout/BackgroundStyle.dart';
import '../../../layout/floating_action_button_location.dart';
import '../../../models/notice_model.dart';
import '../../../routes/app_routes.dart';
import '../../group/cubit/group_cubit.dart';
import '../cubit/notice_cubit.dart';
import '../../../core/services/auth_service.dart';

class NoticeScreen extends StatefulWidget {
  const NoticeScreen({super.key});

  @override
  State<NoticeScreen> createState() => _NoticeScreenState();
}

class _NoticeScreenState extends State<NoticeScreen> {
  String? _groupId;
  final AuthService _authService = AuthService();
  bool _isAdmin = false;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _getUserInfo();
  }

  Future<void> _getUserInfo() async {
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
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is Map<String, dynamic>) {
      // Handle if arguments passed as a map with groupId and isAdmin
      final groupId = args['groupId'] as String?;
      final isAdmin = args['isAdmin'] as bool?;

      if (groupId != null) {
        setState(() {
          _groupId = groupId;
          _isAdmin = isAdmin ?? false;
        });
        context.read<NoticeCubit>().loadNotices(groupId);
      } else {
        // If no groupId specified, load all group notices
        _loadAllGroupNotices();
      }
    } else if (args is String) {
      // Handle if only groupId is passed
      setState(() {
        _groupId = args;
      });
      context.read<NoticeCubit>().loadNotices(args);

      // Check admin status from GroupCubit if available
      final groupState = context.read<GroupCubit>().state;
      if (groupState is GroupLoaded) {
        setState(() {
          _isAdmin = _userId != null && groupState.group.isAdmin(_userId!);
        });
      }
    } else {
      // No arguments passed, load all group notices
      _loadAllGroupNotices();
    }
  }

// Add this method to _NoticeScreenState:
  Future<void> _loadAllGroupNotices() async {
    if (_userId == null) {
      await _getUserInfo();
    }

    if (_userId != null) {
      final groupIds = await context.read<GroupCubit>().getUserGroupIds(_userId!);
      context.read<NoticeCubit>().loadAllGroupNotices(groupIds);

      // No specific group selected, so user can't add new notices
      setState(() {
        _isAdmin = false;
        _groupId = null;
      });
    }
  }

  void _navigateToAddNotice() {
    if (!_isAdmin || _groupId == null) return;

    Navigator.pushNamed(context, AppRoutes.addNotice, arguments: _groupId).then(
          (_) {
        if (_groupId != null) {
          context.read<NoticeCubit>().loadNotices(_groupId!);
        }
      },
    );
  }


  void _deleteNotice(String noticeId) {
    if (!_isAdmin || _groupId == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Notice'),
        content: const Text('Are you sure you want to delete this notice? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close the dialog first

              // Show loading indicator
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Deleting notice...'),
                  duration: Duration(seconds: 1),
                ),
              );

              // Delete the notice
              context.read<NoticeCubit>().deleteNotice(_groupId!, noticeId).then((_) {
                // Close the bottom sheet after deletion is successful
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notice deleted successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              }).catchError((error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to delete notice: ${error.toString()}'),
                    backgroundColor: Colors.red,
                  ),
                );
              });
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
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
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              title: const Text('Notices', style: TextStyle(fontSize: 22)),
              elevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: _groupId == null
                      ? const Center(child: Text('No group selected'))
                      : _buildNoticesList(),
                ),
                const SizedBox(height: 120),
                // Your bottom padding
              ],
            ),
            floatingActionButton: _isAdmin && _groupId != null
                ? FloatingActionButton(
              onPressed: _navigateToAddNotice,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add),
            )
                : null,
            floatingActionButtonLocation: EndFloatUpLocation(offsetY: 65),
          ),
        ],
      ),
    );
  }

  Widget _buildNoticesList() {
    return BlocBuilder<NoticeCubit, NoticeState>(
      builder: (context, state) {
        if (state is NoticeLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is NoticeLoaded) {
          final notices = state.notices;

          if (notices.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No notices yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Any announcements or alerts will appear here',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            );
          }

          // Separate pinned and unpinned notices
          final pinnedNotices = notices.where((n) => n.isPinned).toList();
          final unpinnedNotices = notices.where((n) => !n.isPinned).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (pinnedNotices.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.only(left: 8, bottom: 8),
                    child: Text(
                      'Pinned',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  ...pinnedNotices.map((notice) => _buildNoticeCard(notice)),
                  const Divider(height: 32),
                ],

                if (unpinnedNotices.isNotEmpty) ...[
                  if (pinnedNotices.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.only(left: 8, bottom: 8),
                      child: Text(
                        'All Notices',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ...unpinnedNotices.map((notice) => _buildNoticeCard(notice)),
                ],
              ],
            ),
          );
        } else if (state is NoticeError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 56,
                  color: AppColors.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error loading notices',
                  style: TextStyle(fontSize: 18, color: Colors.grey.shade800),
                ),
                const SizedBox(height: 8),
                Text(
                  state.message,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    if (_groupId != null) {
                      context.read<NoticeCubit>().loadNotices(_groupId!);
                    }
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          );
        }

        return const Center(child: Text('No notices available'));
      },
    );
  }

  Widget _buildNoticeCard(NoticeModel notice) {
    final Color typeColor = _getNoticeTypeColor(notice.type);
    final bool isExpired = notice.isExpired;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: notice.isPinned ? 2 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: notice.isPinned
              ? BorderSide(
            color: AppColors.primary.withValues(alpha: 0.5),
            width: 1,
          )
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            _showNoticeDetails(notice);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getNoticeTypeIcon(notice.type),
                        color: typeColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  notice.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isExpired
                                        ? Colors.grey
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                              if (notice.isPinned)
                                const Icon(
                                  Icons.push_pin,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notice.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: isExpired
                                  ? Colors.grey
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: Helpers.stringToColor(
                            notice.authorName,
                          ),
                          child: Text(
                            Helpers.getInitials(notice.authorName),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          notice.authorName,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _formatTimeAgo(notice.timestamp),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
                if (isExpired)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Expired',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showNoticeDetails(NoticeModel notice) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with title and type
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _getNoticeTypeColor(
                          notice.type,
                        ).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _getNoticeTypeIcon(notice.type),
                        color: _getNoticeTypeColor(notice.type),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  notice.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (notice.isPinned)
                                const Icon(
                                  Icons.push_pin,
                                  color: AppColors.primary,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                notice.type.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _getNoticeTypeColor(
                                    notice.type,
                                  ),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (notice.isExpired) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(
                                      4,
                                    ),
                                  ),
                                  child: Text(
                                    'Expired',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Notice description
                Text(
                  notice.description,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 24),
                // Author information
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Helpers.stringToColor(
                        notice.authorName,
                      ),
                      child: Text(
                        Helpers.getInitials(notice.authorName),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notice.authorName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Posted on ${DateFormat('MMMM d, yyyy • h:mm a').format(notice.timestamp)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (notice.expiryDate != null) ...[
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Expiry Date',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                DateFormat(
                                  'MMMM d, yyyy • h:mm a',
                                ).format(notice.expiryDate!),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_isAdmin) ...[
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _deleteNotice(notice.id),
                          icon: const Icon(Icons.delete),
                          label: const Text('Delete'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getNoticeTypeIcon(NoticeType type) {
    switch (type) {
      case NoticeType.announcement:
        return Icons.campaign;
      case NoticeType.alert:
        return Icons.warning_amber;
      case NoticeType.reminder:
        return Icons.event_note;
      case NoticeType.info:
        return Icons.info;
    }
  }

  Color _getNoticeTypeColor(NoticeType type) {
    switch (type) {
      case NoticeType.announcement:
        return AppColors.primary;
      case NoticeType.alert:
        return Colors.red;
      case NoticeType.reminder:
        return Colors.amber.shade700;
      case NoticeType.info:
        return Colors.blue;
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);

    if (difference.inDays > 7) {
      return DateFormat('MMM d').format(dateTime);
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
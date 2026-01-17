// lib/features/group/screens/join_group_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/group_cubit.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/strings.dart';
import '../../../core/services/auth_service.dart';
import '../../../routes/app_routes.dart';
import '../widgets/qr_code_scanner.dart';

class JoinGroupScreen extends StatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  State<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends State<JoinGroupScreen> {
  final _groupIdController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isScanning = false;

  @override
  void dispose() {
    _groupIdController.dispose();
    super.dispose();
  }

  void _toggleScanMode() {
    setState(() {
      _isScanning = !_isScanning;
    });
  }

  void _handleJoinGroup() async {
    final groupId = _groupIdController.text.trim();
    if (groupId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a group ID'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    try {
      // Get current user
      final userModel = await _authService.getCurrentUserModel();
      if (userModel == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User not found. Please log in again.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      // Join group
      context.read<GroupCubit>().joinGroup(groupId, userModel);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _onQrCodeDetected(String code) {
    setState(() {
      _isScanning = false;
      _groupIdController.text = code;
    });
    _handleJoinGroup();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.joinGroup)),
      body: BlocConsumer<GroupCubit, GroupState>(
        listener: (context, state) {
          if (state is GroupJoined) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Successfully joined the group!'),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.pushReplacementNamed(
              context,
              AppRoutes.groupDashboard,
              arguments: state.groupId,
            );
          } else if (state is GroupError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (_isScanning) {
            return QrCodeScanner(
              onDetect: _onQrCodeDetected,
              onCancel: _toggleScanMode,
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // QR code icon
                Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.only(bottom: 24),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.2),
                    child: Icon(
                      Icons.qr_code,
                      size: 50,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),

                // Scan QR code button
                ElevatedButton.icon(
                  onPressed: state is GroupLoading ? null : _toggleScanMode,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text(AppStrings.scanQrCode),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Divider(thickness: 1, height: 32),
                ),

                const Text(
                  'OR',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),

                const SizedBox(height: 16),

                // Group ID field
                TextFormField(
                  controller: _groupIdController,
                  decoration: const InputDecoration(
                    labelText: AppStrings.groupId,
                    hintText: AppStrings.enterGroupId,
                    prefixIcon: Icon(Icons.group),
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 24),

                // lib/features/group/screens/join_group_screen.dart (continued)
                // Join button
                ElevatedButton(
                  onPressed: state is GroupLoading ? null : _handleJoinGroup,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child:
                      state is GroupLoading
                          ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : const Text(AppStrings.joinGroup),
                ),

                const SizedBox(height: 16),

                // Info text
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    'Ask your group admin for the Group ID or QR code to join.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

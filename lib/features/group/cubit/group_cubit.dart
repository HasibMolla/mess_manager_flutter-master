import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/services/firestore_service.dart';
import '../../../models/group_model.dart';
import '../../../models/user_model.dart';

// Group State
abstract class GroupState extends Equatable {
  const GroupState();

  @override
  List<Object?> get props => [];
}

class GroupInitial extends GroupState {}

class GroupLoading extends GroupState {}

class GroupsLoaded extends GroupState {
  final List<GroupModel> groups;

  const GroupsLoaded(this.groups);

  @override
  List<Object?> get props => [groups];
}

class GroupLoaded extends GroupState {
  final GroupModel group;

  const GroupLoaded(this.group);

  @override
  List<Object?> get props => [group];
}

class GroupCreated extends GroupState {
  final String groupId;

  const GroupCreated(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

class GroupJoined extends GroupState {
  final String groupId;

  const GroupJoined(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

class GroupError extends GroupState {
  final String message;

  const GroupError(this.message);

  @override
  List<Object?> get props => [message];
}

// Group Cubit
class GroupCubit extends Cubit<GroupState> {
  final FirestoreService _firestoreService;

  // Track active streams to prevent multiple subscriptions
  Map<String, Stream<List<GroupModel>>> _activeUserGroupStreams = {};
  Map<String, Stream<GroupModel>> _activeGroupStreams = {};

  GroupCubit(this._firestoreService) : super(GroupInitial());

  Future<void> loadUserGroups(String userId) async {
    // Don't emit loading state if it's just a refresh
    if (state is! GroupsLoaded) {
      emit(GroupLoading());
    }

    print("Loading groups for user: $userId");

    try {
      // Cancel previous stream if it exists
      _activeUserGroupStreams[userId] = _firestoreService.userGroupsStreamAlternative(userId);

      _activeUserGroupStreams[userId]!.listen(
            (groups) {
          print("Groups loaded: ${groups.length}");
          // Filter out any null groups if they exist
          final validGroups = groups.where((group) => group !=null).toList();
          emit(GroupsLoaded(validGroups));
        },
        onError: (error) {
          print("Error loading groups: $error");
          emit(GroupError("Failed to load groups: ${error.toString()}"));
        },
        onDone: () {
          print("Group stream closed for user: $userId");
        },
      );
    } catch (e) {
      print("Exception in loadUserGroups: $e");
      emit(GroupError("Error loading groups: ${e.toString()}"));
    }
  }

  Future<void> loadGroup(String groupId) async {
    emit(GroupLoading());
    print("Loading group with ID: $groupId");

    try {
      // Cancel previous stream if it exists
      _activeGroupStreams[groupId] = _firestoreService.groupStream(groupId);

      _activeGroupStreams[groupId]!.listen(
            (group) {
          print("Group loaded: ${group.name}");
          emit(GroupLoaded(group));
        },
        onError: (error) {
          print("Error loading group: $error");
          emit(GroupError("Failed to load group: ${error.toString()}"));
        },
        onDone: () {
          print("Group stream closed for group: $groupId");
        },
      );
    } catch (e) {
      print("Exception in loadGroup: $e");
      emit(GroupError("Error loading group: ${e.toString()}"));
    }
  }

  // Create a new group
  Future<void> createGroup({
    required String name,
    required String description,
    required UserModel creator,
  }) async {
    emit(GroupLoading());
    print("Creating group: $name by user: ${creator.id}");

    try {
      // Create a new group with the creator as admin
      final creatorMember = GroupMember(
        userId: creator.id,
        name: creator.name,
        email: creator.email,
        photoUrl: creator.photoUrl,
        role: MemberRole.admin,
        joinedAt: DateTime.now(),
      );

      final group = GroupModel(
        id: '',
        name: name,
        description: description,
        createdAt: DateTime.now(),
        createdBy: creator.id,
        members: [creatorMember],
        qrCode: null,
      );

      final groupId = await _firestoreService.createGroup(group);
      print("Group created with ID: $groupId");
      emit(GroupCreated(groupId));

      // Load user groups to refresh the list
      loadUserGroups(creator.id);
    } catch (e) {
      print("Error creating group: $e");
      emit(GroupError("Failed to create group: ${e.toString()}"));
    }
  }

  Future<void> joinGroup(String groupId, UserModel user) async {
    emit(GroupLoading());
    print("User ${user.id} joining group: $groupId");

    try {
      // Get the group
      final group = await _firestoreService.getGroup(groupId);
      if (group == null) {
        print("Group not found: $groupId");
        emit(const GroupError('Group not found'));
        return;
      }

      // Check if user is already a member
      final isMember = group.members.any((member) => member.userId == user.id);
      if (isMember) {
        print("User is already a member of this group");
        emit(GroupJoined(groupId));

        // Load user groups to refresh the list
        loadUserGroups(user.id);
        return;
      }

      // Add user as a member
      final newMember = GroupMember(
        userId: user.id,
        name: user.name,
        email: user.email,
        photoUrl: user.photoUrl,
        role: MemberRole.member,
        joinedAt: DateTime.now(),
      );

      await _firestoreService.addMemberToGroup(groupId, newMember);
      print("User added to group successfully");
      emit(GroupJoined(groupId));

      // Load user groups to refresh the list
      loadUserGroups(user.id);
    } catch (e) {
      print("Error joining group: $e");
      emit(GroupError("Failed to join group: ${e.toString()}"));
    }
  }

  Future<void> leaveGroup(String groupId, String userId) async {
    emit(GroupLoading());
    print("User $userId leaving group: $groupId");

    try {
      await _firestoreService.removeMemberFromGroup(groupId, userId);
      print("User removed from group successfully");

      // Load user groups to refresh the list
      loadUserGroups(userId);
    } catch (e) {
      print("Error leaving group: $e");
      emit(GroupError("Failed to leave group: ${e.toString()}"));
    }
  }

  Future<void> updateMemberRole(String groupId, String userId, MemberRole role) async {
    emit(GroupLoading());
    print("Updating role for user $userId in group $groupId to ${role.toString()}");

    try {
      await _firestoreService.updateMemberRole(groupId, userId, role);
      print("Member role updated successfully");
      loadGroup(groupId);
    } catch (e) {
      print("Error updating member role: $e");
      emit(GroupError("Failed to update member role: ${e.toString()}"));
    }
  }

  Future<void> updateGroup(GroupModel group) async {
    emit(GroupLoading());
    print("Updating group: ${group.id}");

    try {
      await _firestoreService.updateGroup(group);
      print("Group updated successfully");
      emit(GroupLoaded(group));
    } catch (e) {
      print("Error updating group: $e");
      emit(GroupError("Failed to update group: ${e.toString()}"));
    }
  }

  @override
  Future<void> close() {
    _activeUserGroupStreams.clear();
    _activeGroupStreams.clear();
    return super.close();
  }

  Future<List<String>> getUserGroupIds(String userId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('groups')
          .get();

      return querySnapshot.docs.map((doc) => doc.id).toList();
    } catch (e) {
      throw Exception('Failed to get user groups: $e');
    }
  }
}
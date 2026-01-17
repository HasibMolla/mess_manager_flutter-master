import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/firestore_service.dart';
import '../../../models/group_model.dart';

// Member State
abstract class MemberState {
  const MemberState();

  List<Object?> get props => [];
}

class MemberInitial extends MemberState {}

class MemberLoading extends MemberState {}

class MembersLoaded extends MemberState {
  final List<GroupMember> members;

  const MembersLoaded(this.members);

  @override
  List<Object?> get props => [members];
}

class MemberRoleUpdated extends MemberState {
  final String userId;
  final MemberRole role;

  const MemberRoleUpdated(this.userId, this.role);

  @override
  List<Object?> get props => [userId, role];
}

class MemberRemoved extends MemberState {
  final String userId;

  const MemberRemoved(this.userId);

  @override
  List<Object?> get props => [userId];
}

class MemberError extends MemberState {
  final String message;

  const MemberError(this.message);

  @override
  List<Object?> get props => [message];
}

// Member Cubit
class MemberCubit extends Cubit<MemberState> {
  final FirestoreService _firestoreService;

  MemberCubit(this._firestoreService) : super(MemberInitial());

  Future<void> loadMembers(String groupId) async {
    emit(MemberLoading());

    try {
      final group = await _firestoreService.getGroup(groupId);
      if (group != null) {
        emit(MembersLoaded(group.members));
      } else {
        emit(const MemberError('Group not found'));
      }
    } catch (e) {
      emit(MemberError(e.toString()));
    }
  }

  // lib/features/members/cubit/member_cubit.dart (continued)
  Future<void> updateMemberRole(String groupId, String userId, MemberRole role) async {
    emit(MemberLoading());

    try {
      await _firestoreService.updateMemberRole(groupId, userId, role);
      emit(MemberRoleUpdated(userId, role));
      loadMembers(groupId);
    } catch (e) {
      emit(MemberError(e.toString()));
    }
  }

  Future<void> removeMember(String groupId, String userId) async {
    emit(MemberLoading());

    try {
      await _firestoreService.removeMemberFromGroup(groupId, userId);
      emit(MemberRemoved(userId));
      loadMembers(groupId);
    } catch (e) {
      emit(MemberError(e.toString()));
    }
  }
}
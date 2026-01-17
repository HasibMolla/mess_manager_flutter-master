import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/firestore_service.dart';
import '../../../models/notice_model.dart';

// Define the states
abstract class NoticeState {}

class NoticeInitial extends NoticeState {}

class NoticeLoading extends NoticeState {}

class NoticeLoaded extends NoticeState {
  final List<NoticeModel> notices;

  NoticeLoaded(this.notices);
}

class NoticeError extends NoticeState {
  final String message;

  NoticeError(this.message);
}

// Define the cubit
class NoticeCubit extends Cubit<NoticeState> {
  final FirestoreService _firestoreService;

  NoticeCubit(this._firestoreService) : super(NoticeInitial());

  Future<void> loadNotices(String groupId) async {
    try {
      emit(NoticeLoading());
      final notices = await _firestoreService.getNotices(groupId);
      emit(NoticeLoaded(notices));
    } catch (e) {
      emit(NoticeError('Failed to load notices: ${e.toString()}'));
    }
  }

  Future<void> addNotice(NoticeModel notice) async {
    try {
      await _firestoreService.addNotice(notice);
      // Reload notices to reflect the changes
      loadNotices(notice.groupId);
    } catch (e) {
      emit(NoticeError('Failed to add notice: ${e.toString()}'));
      rethrow; // Re-throw to handle in UI
    }
  }

  Future<void> updateNotice(NoticeModel notice) async {
    try {
      await _firestoreService.updateNotice(notice);
      // Reload notices to reflect the changes
      loadNotices(notice.groupId);
    } catch (e) {
      emit(NoticeError('Failed to update notice: ${e.toString()}'));
      rethrow;
    }
  }

  Future<void> deleteNotice(String noticeId, String groupId) async {
    try {
      await _firestoreService.deleteNotice(noticeId, groupId); // Missing groupId parameter
      loadNotices(groupId);
    } catch (e) {
      emit(NoticeError('Failed to delete notice: ${e.toString()}'));
      rethrow;
    }
  }
  Future<void> togglePinNotice(NoticeModel notice) async {
    try {
      final updatedNotice = notice.copyWith(isPinned: !notice.isPinned);
      await _firestoreService.updateNotice(updatedNotice);
      // Reload notices to reflect the changes
      loadNotices(notice.groupId);
    } catch (e) {
      emit(NoticeError('Failed to update notice: ${e.toString()}'));
      rethrow;
    }
  }
  Future<void> loadAllGroupNotices(List<String> groupIds) async {
    try {
      emit(NoticeLoading());
      List<NoticeModel> allNotices = [];

      for (String groupId in groupIds) {
        final notices = await _firestoreService.getNotices(groupId);
        allNotices.addAll(notices);
      }

      // Sort all notices by timestamp
      allNotices.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      emit(NoticeLoaded(allNotices));
    } catch (e) {
      emit(NoticeError('Failed to load notices: ${e.toString()}'));
    }
  }

}
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/firestore_service.dart';

abstract class ReportState {
  const ReportState();

  List<Object?> get props => [];
}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {}

class ReportLoaded extends ReportState {
  final Map<String, dynamic> groupSummary;
  final DateTime startDate;
  final DateTime endDate;

  const ReportLoaded(
      this.groupSummary,
      this.startDate,
      this.endDate,
      );

  @override
  List<Object?> get props => [groupSummary, startDate, endDate];
}

class UserReportLoaded extends ReportState {
  final Map<String, dynamic> userSummary;
  final String userId;
  final DateTime startDate;
  final DateTime endDate;

  const UserReportLoaded(
      this.userSummary,
      this.userId,
      this.startDate,
      this.endDate,
      );

  @override
  List<Object?> get props => [userSummary, userId, startDate, endDate];
}

class ReportError extends ReportState {
  final String message;

  const ReportError(this.message);

  @override
  List<Object?> get props => [message];
}

// Report Cubit
class ReportCubit extends Cubit<ReportState> {
  final FirestoreService _firestoreService;

  ReportCubit(this._firestoreService) : super(ReportInitial());

  Future<void> loadGroupSummary(String groupId, DateTime startDate, DateTime endDate) async {
    emit(ReportLoading());

    try {
      final summary = await _firestoreService.getGroupSummary(groupId, startDate, endDate);
      emit(ReportLoaded(summary, startDate, endDate));
    } catch (e) {
      emit(ReportError(e.toString()));
    }
  }
  Future<void> loadUserSummary(String groupId, String userId, DateTime startDate, DateTime endDate) async {
    emit(ReportLoading());

    try {
      final summary = await _firestoreService.getUserSummary(groupId, userId, startDate, endDate);
      emit(UserReportLoaded(summary, userId, startDate, endDate));
    } catch (e) {
      emit(ReportError(e.toString()));
    }
  }


}
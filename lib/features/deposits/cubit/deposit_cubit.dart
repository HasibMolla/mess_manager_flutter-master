import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/firestore_service.dart';
import '../../../models/deposit_model.dart';

// Deposit State
abstract class DepositState {
  const DepositState();

  List<Object?> get props => [];
}

class DepositInitial extends DepositState {}

class DepositLoading extends DepositState {}

class DepositsLoaded extends DepositState {
  final List<DepositModel> deposits;
  final double totalDeposits;
  final Map<String, double> depositsByUser;

  const DepositsLoaded(
      this.deposits,
      this.totalDeposits,
      this.depositsByUser,
      );

  @override
  List<Object?> get props => [deposits, totalDeposits, depositsByUser];
}

class DepositSaved extends DepositState {
  final String depositId;

  const DepositSaved(this.depositId);

  @override
  List<Object?> get props => [depositId];
}

class DepositDeleted extends DepositState {}

class DepositError extends DepositState {
  final String message;

  const DepositError(this.message);

  @override
  List<Object?> get props => [message];
}

// Deposit Cubit
class DepositCubit extends Cubit<DepositState> {
  final FirestoreService _firestoreService;

  DepositCubit(this._firestoreService) : super(DepositInitial());

  Future<void> loadDeposits(String groupId, {DateTime? startDate, DateTime? endDate, String? userId}) async {
    emit(DepositLoading());

    try {
      _firestoreService.depositsStream(groupId, startDate: startDate, endDate: endDate, userId: userId).listen(
            (deposits) {
          // Calculate total deposits
          final totalDeposits = deposits.fold<double>(
            0,
                (sum, deposit) => sum + deposit.amount,
          );

          // Group deposits by user
          final depositsByUser = <String, double>{};
          for (final deposit in deposits) {
            depositsByUser[deposit.userId] = (depositsByUser[deposit.userId] ?? 0) + deposit.amount;
          }

          emit(DepositsLoaded(deposits, totalDeposits, depositsByUser));
        },
        onError: (error) {
          emit(DepositError(error.toString()));
        },
      );
    } catch (e) {
      emit(DepositError(e.toString()));
    }
  }

  Future<void> addDeposit(DepositModel deposit) async {
    emit(DepositLoading());

    try {
      final id = await _firestoreService.addDeposit(deposit);
      emit(DepositSaved(id));
    } catch (e) {
      emit(DepositError(e.toString()));
    }
  }

  Future<void> updateDeposit(DepositModel deposit) async {
    emit(DepositLoading());

    try {
      await _firestoreService.updateDeposit(deposit);
      emit(DepositSaved(deposit.id));
    } catch (e) {
      emit(DepositError(e.toString()));
    }
  }

  Future<void> deleteDeposit(String depositId) async {
    emit(DepositLoading());

    try {
      await _firestoreService.deleteDeposit(depositId);
      emit(DepositDeleted());
    } catch (e) {
      emit(DepositError(e.toString()));
    }
  }
}
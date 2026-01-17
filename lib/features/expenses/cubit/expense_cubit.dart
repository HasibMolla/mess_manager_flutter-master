import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/firestore_service.dart';
import '../../../models/expense_model.dart';

// Expense State
abstract class ExpenseState {
  const ExpenseState();

  List<Object?> get props => [];
}

class ExpenseInitial extends ExpenseState {}

class ExpenseLoading extends ExpenseState {}

class ExpensesLoaded extends ExpenseState {
  final List<ExpenseModel> expenses;
  final double totalExpenses;
  final Map<ExpenseCategory, double> expensesByCategory;

  const ExpensesLoaded(
      this.expenses,
      this.totalExpenses,
      this.expensesByCategory,
      );

  @override
  List<Object?> get props => [expenses, totalExpenses, expensesByCategory];
}

class ExpenseSaved extends ExpenseState {
  final String expenseId;

  const ExpenseSaved(this.expenseId);

  @override
  List<Object?> get props => [expenseId];
}

class ExpenseDeleted extends ExpenseState {}

class ExpenseError extends ExpenseState {
  final String message;

  const ExpenseError(this.message);

  @override
  List<Object?> get props => [message];
}

// Expense Cubit
class ExpenseCubit extends Cubit<ExpenseState> {
  final FirestoreService _firestoreService;

  ExpenseCubit(this._firestoreService) : super(ExpenseInitial());

  Future<void> loadExpenses(String groupId, {DateTime? startDate, DateTime? endDate, ExpenseCategory? category}) async {
    emit(ExpenseLoading());

    try {
      _firestoreService.expensesStream(groupId, startDate: startDate, endDate: endDate, category: category).listen(
            (expenses) {
          // Calculate total expenses
          final totalExpenses = expenses.fold<double>(
            0,
                (sum, expense) => sum + expense.amount,
          );

          // Group expenses by category
          final expensesByCategory = <ExpenseCategory, double>{};
          for (final expense in expenses) {
            final category = expense.category;
            expensesByCategory[category] = (expensesByCategory[category] ?? 0) + expense.amount;
          }

          emit(ExpensesLoaded(expenses, totalExpenses, expensesByCategory));
        },
        onError: (error) {
          emit(ExpenseError(error.toString()));
        },
      );
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> addExpense(ExpenseModel expense) async {
    emit(ExpenseLoading());

    try {
      final id = await _firestoreService.addExpense(expense);
      emit(ExpenseSaved(id));
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    emit(ExpenseLoading());

    try {
      await _firestoreService.updateExpense(expense);
      emit(ExpenseSaved(expense.id));
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    emit(ExpenseLoading());

    try {
      await _firestoreService.deleteExpense(expenseId);
      emit(ExpenseDeleted());
    } catch (e) {
      emit(ExpenseError(e.toString()));
    }
  }
}
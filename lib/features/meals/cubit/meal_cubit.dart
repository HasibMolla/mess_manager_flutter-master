import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/firestore_service.dart';
import '../../../models/meal_entry_model.dart';
import '../../../models/meal_rate_model.dart';

// Meal State
abstract class MealState {
  const MealState();

  List<Object?> get props => [];
}

class MealInitial extends MealState {}

class MealLoading extends MealState {}

class MealEntriesLoaded extends MealState {
  final List<MealEntry> entries;
  final MealRateModel? mealRate;

  const MealEntriesLoaded(this.entries, {this.mealRate});

  @override
  List<Object?> get props => [entries, mealRate];
}

class MealSaved extends MealState {
  final String mealEntryId;

  const MealSaved(this.mealEntryId);

  @override
  List<Object?> get props => [mealEntryId];
}

class MealDeleted extends MealState {}

class MealError extends MealState {
  final String message;

  const MealError(this.message);

  @override
  List<Object?> get props => [message];
}

// Meal Cubit
class MealCubit extends Cubit<MealState> {
  final FirestoreService _firestoreService;

  MealCubit(this._firestoreService) : super(MealInitial());

  Future<void> loadGroupMeals(
    String groupId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    emit(MealLoading());

    try {
      // Calculate meal rate
      final mealRate = await _firestoreService.calculateMealRate(
        groupId,
        startDate ?? DateTime.now().subtract(const Duration(days: 30)),
        endDate ?? DateTime.now(),
      );

      // Load meal entries
      _firestoreService
          .mealEntriesStream(groupId, startDate: startDate, endDate: endDate)
          .listen(
            (entries) {
              emit(MealEntriesLoaded(entries, mealRate: mealRate));
            },
            onError: (error) {
              emit(MealError(error.toString()));
            },
          );
    } catch (e) {
      emit(MealError(e.toString()));
    }
  }

  Future<void> loadUserMeals(
    String groupId,
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    emit(MealLoading());

    try {
      // Calculate meal rate
      final mealRate = await _firestoreService.calculateMealRate(
        groupId,
        startDate ?? DateTime.now().subtract(const Duration(days: 30)),
        endDate ?? DateTime.now(),
      );

      // Load user meal entries
      _firestoreService
          .userMealEntriesStream(
            groupId,
            userId,
            startDate: startDate,
            endDate: endDate,
          )
          .listen(
            (entries) {
              emit(MealEntriesLoaded(entries, mealRate: mealRate));
            },
            onError: (error) {
              emit(MealError(error.toString()));
            },
          );
    } catch (e) {
      emit(MealError(e.toString()));
    }
  }

  Future<void> addMealEntry(MealEntry mealEntry) async {
    emit(MealLoading());

    try {
      final id = await _firestoreService.addMealEntry(mealEntry);
      emit(MealSaved(id));
    } catch (e) {
      emit(MealError(e.toString()));
    }
  }

  Future<void> updateMealEntry(MealEntry mealEntry) async {
    emit(MealLoading());

    try {
      await _firestoreService.updateMealEntry(mealEntry);
      emit(MealSaved(mealEntry.id));
    } catch (e) {
      emit(MealError(e.toString()));
    }
  }


  Future<void> deleteMealEntry(String mealEntryId) async {
    emit(MealLoading());

    try {
      await _firestoreService.deleteMealEntry(mealEntryId);
      emit(MealDeleted());
    } catch (e) {
      emit(MealError(e.toString()));
    }
  }
}

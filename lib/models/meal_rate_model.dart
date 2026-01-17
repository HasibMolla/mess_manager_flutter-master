
class MealRateModel {
  final double totalExpense;
  final double totalMeals;
  final double mealRate;
  final DateTime calculatedAt;

  MealRateModel({
    required this.totalExpense,
    required this.totalMeals,
    required this.mealRate,
    required this.calculatedAt,
  });

  factory MealRateModel.calculate({
    required double totalExpense,
    required double totalMeals,
  }) {
    final mealRate = totalMeals > 0 ? totalExpense / totalMeals : 0.0;
    return MealRateModel(
      totalExpense: totalExpense,
      totalMeals: totalMeals,
      mealRate: mealRate,
      calculatedAt: DateTime.now(),
    );
  }
}
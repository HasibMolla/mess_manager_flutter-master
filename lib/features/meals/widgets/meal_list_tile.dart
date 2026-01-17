// lib/features/meals/widgets/meal_list_tile.dart
import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/meal_entry_model.dart';

class MealListTile extends StatelessWidget {
  final MealEntry entry;
  final double mealRate;
  final VoidCallback? onDelete;
  final bool showUserName;

  const MealListTile({
    super.key,
    required this.entry,
    required this.mealRate,
    this.onDelete,
    this.showUserName = true,
  });

  @override
  Widget build(BuildContext context) {
    final totalMeals = entry.totalMeals;
    final cost = totalMeals * mealRate;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date and cost row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Date and user info
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Helpers.formatDate(entry.date),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (showUserName) ...[
                      const SizedBox(height: 4),
                      Text(
                        entry.userName,
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ],
                ),

                // Cost info
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total: ${totalMeals.toStringAsFixed(1)} meals',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cost: ${Helpers.formatCurrency(cost)}',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Meal counts and delete button
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      _buildMealChip(
                        'Breakfast',
                        entry.breakfast.toStringAsFixed(1),
                        AppColors.breakfast,
                      ),
                      _buildMealChip(
                        'Lunch',
                        entry.lunch.toStringAsFixed(1),
                        AppColors.lunch,
                      ),
                      _buildMealChip(
                        'Dinner',
                        entry.dinner.toStringAsFixed(1),
                        AppColors.dinner,
                      ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.error,
                    ),
                    onPressed: onDelete,
                    tooltip: 'Delete Entry',
                  ),
              ],
            ),

            // Optional note
            if (entry.note != null && entry.note!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Note: ${entry.note}',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey[600],
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMealChip(String label, String value, Color color) {
    return Chip(
      label: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 12),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.normal),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      backgroundColor: color.withValues(alpha: 0.2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

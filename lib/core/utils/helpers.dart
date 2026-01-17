import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import '../constants/colors.dart';

class Helpers {
  // Date formatting
  static String formatDate(DateTime date) {
    return DateFormat('d MMM, yyyy').format(date);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('dd/MM/yy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('d MMM , yyyy - h:mm a').format(date);
  }

  static String formatTime(DateTime time) {
    return DateFormat('h:mm a').format(time);
  }

  // Currency formatting
  static String formatCurrency(double amount) {
    return NumberFormat.currency(symbol: '৳').format(amount);
  }

  // Number formatting
  static String formatNumber(double number, {int decimalPlaces = 2}) {
    return NumberFormat.decimalPattern().format(number);
  }
  // Get color for expense category
  static Color getCategoryColor(String category) {
    switch (category) {
      case 'meal':
        return AppColors.mealCategory;
      case 'utility':
        return AppColors.utilityCategory;
      case 'rent':
        return AppColors.rentCategory;
      case 'maintenance':
        return AppColors.maintenanceCategory;
      case 'other':
      default:
        return AppColors.otherCategory;
    }
  }

  // Get meal type color
  static Color getMealTypeColor(String mealType) {
    switch (mealType) {
      case 'breakfast':
        return AppColors.breakfast;
      case 'lunch':
        return AppColors.lunch;
      case 'dinner':
        return AppColors.dinner;
      default:
        return Colors.grey;
    }
  }

  // Get category icon
  static IconData getCategoryIcon(String category) {
    switch (category) {
      case 'meal':
        return Icons.restaurant;
      case 'utility':
        return Icons.bolt;
      case 'rent':
        return Icons.home;
      case 'maintenance':
        return Icons.build;
      case 'other':
      default:
        return Icons.category;
    }
  }

  // Get first two characters of a name for avatar
  static String getInitials(String name) {
    if (name.isEmpty) return '';

    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (name.length >= 2) {
      return name.substring(0, 2).toUpperCase();
    } else {
      return name.toUpperCase();
    }
  }

  // Show a snackbar
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Show a confirmation dialog
  static Future<bool> showConfirmDialog(
    BuildContext context,
    String title,
    String content, {
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(cancelText),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(confirmText),
              ),
            ],
          ),
    );

    return result ?? false;
  }

  // Generate a random color based on a string
  static Color stringToColor(String str) {
    int hash = 0;
    for (var i = 0; i < str.length; i++) {
      hash = str.codeUnitAt(i) + ((hash << 5) - hash);
    }

    final finalHash = hash.abs() % 360;
    return HSLColor.fromAHSL(1.0, finalHash.toDouble(), 0.7, 0.5).toColor();
  }
}

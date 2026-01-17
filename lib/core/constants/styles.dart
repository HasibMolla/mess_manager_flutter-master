import 'package:flutter/material.dart';
import 'colors.dart';

class AppStyles {
  static final TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.bold,
      color: AppColors.onBackground,
      fontFamily: 'kalpurush',
    ),
    displayMedium: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.bold,
      color: AppColors.onBackground,
      fontFamily: 'kalpurush',
    ),
    displaySmall: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      color: AppColors.onBackground,
      fontFamily: 'kalpurush',
    ),
    headlineMedium: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: AppColors.onBackground,
      fontFamily: 'kalpurush',
    ),
    headlineSmall: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppColors.onBackground,
      fontFamily: 'kalpurush',
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppColors.onBackground,
      fontFamily: 'kalpurush',
    ),
    bodyLarge: TextStyle(
      fontSize: 18,
      color: AppColors.onBackground,
      fontFamily: 'kalpurush',
    ),
    bodyMedium: TextStyle(
      fontSize: 16,
      color: AppColors.onBackground,
      fontFamily: 'kalpurush',
    ),
    bodySmall: TextStyle(
      fontSize: 14,
      color: AppColors.onBackground.withOpacity(0.7),
      fontFamily: 'kalpurush',
    ),
  );

  static final TextTheme textThemeDark = TextTheme(
    displayLarge: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.bold,
      color: AppColors.onBackgroundDark,
      fontFamily: 'kalpurush',
    ),
    displayMedium: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.bold,
      color: AppColors.onBackgroundDark,
      fontFamily: 'kalpurush',
    ),
    displaySmall: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      color: AppColors.onBackgroundDark,
      fontFamily: 'kalpurush',
    ),
    headlineMedium: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: AppColors.onBackgroundDark,
      fontFamily: 'kalpurush',
    ),
    headlineSmall: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppColors.onBackgroundDark,
      fontFamily: 'kalpurush',
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppColors.onBackgroundDark,
      fontFamily: 'kalpurush',
    ),
    bodyLarge: TextStyle(
      fontSize: 18,
      color: AppColors.onBackgroundDark,
      fontFamily: 'kalpurush',
    ),
    bodyMedium: TextStyle(
      fontSize: 16,
      color: AppColors.onBackgroundDark,
      fontFamily: 'kalpurush',
    ),
    bodySmall: TextStyle(
      fontSize: 14,
      color: AppColors.onBackgroundDark.withOpacity(0.7),
      fontFamily: 'kalpurush',
    ),
  );

  static final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: AppColors.onPrimary,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
    textStyle: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      fontFamily: 'kalpurush',
    ),
  );

  static final ButtonStyle primaryButtonStyleDark = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primaryDark,
    foregroundColor: AppColors.onPrimaryDark,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
    textStyle: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      fontFamily: 'kalpurush',
    ),
  );

  static final cardDecoration = BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static final cardDecorationDark = BoxDecoration(
    color: AppColors.surfaceDark,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.15),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
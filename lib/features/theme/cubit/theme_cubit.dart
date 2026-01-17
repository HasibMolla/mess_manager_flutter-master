import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// States
abstract class ThemeState {}

class ThemeInitial extends ThemeState {}

class ThemeLoaded extends ThemeState {
  final ThemeMode themeMode;

  ThemeLoaded(this.themeMode);
}

// Cubit
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(ThemeInitial()) {
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final isDarkMode = prefs.getBool('darkMode') ?? false;
    emit(ThemeLoaded(isDarkMode ? ThemeMode.dark : ThemeMode.light));
  }

  Future<void> toggleTheme(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', isDarkMode);
    emit(ThemeLoaded(isDarkMode ? ThemeMode.dark : ThemeMode.light));
  }

  bool isDarkMode() {
    return state is ThemeLoaded &&
        (state as ThemeLoaded).themeMode == ThemeMode.dark;
  }
}

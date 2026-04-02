import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeStorage {
  static const String _themeKey = 'theme_mode';
  final SharedPreferences sharedPreferences;

  ThemeStorage(this.sharedPreferences);

  Future<void> saveThemeMode(ThemeMode mode) async {
    await sharedPreferences.setString(_themeKey, mode.name);
  }

  ThemeMode getThemeMode() {
    final themeName = sharedPreferences.getString(_themeKey);
    if (themeName == null) return ThemeMode.system;
    
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == themeName,
      orElse: () => ThemeMode.system,
    );
  }
}

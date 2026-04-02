import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../utils/theme_storage.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final ThemeStorage themeStorage;

  ThemeCubit(this.themeStorage) : super(themeStorage.getThemeMode());

  void setThemeMode(ThemeMode mode) async {
    await themeStorage.saveThemeMode(mode);
    emit(mode);
  }

  void toggleTheme() {
    if (state == ThemeMode.light) {
      setThemeMode(ThemeMode.dark);
    } else {
      setThemeMode(ThemeMode.light);
    }
  }
}

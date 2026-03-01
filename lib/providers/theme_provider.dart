import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

enum ThemeModeCustom { light, dark, amoled }

class ThemeProvider with ChangeNotifier {
  ThemeModeCustom _mode = ThemeModeCustom.dark;

  ThemeModeCustom get mode => _mode;

  void setMode(ThemeModeCustom mode) {
    _mode = mode;
    notifyListeners();
  }

  ThemeData get themeData {
    switch (_mode) {
      case ThemeModeCustom.light:
        return _lightTheme;
      case ThemeModeCustom.amoled:
        return _amoledTheme;
      case ThemeModeCustom.dark:
      default:
        return _darkTheme;
    }
  }

  static final _darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    primaryColor: AppColors.primary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      surface: AppColors.surface,
    ),
    useMaterial3: true,
  );

  static final _amoledTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Colors.black,
    primaryColor: AppColors.primary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      surface: const Color(0xFF121212),
    ),
    useMaterial3: true,
  );

  static final _lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF8F9FA),
    primaryColor: AppColors.primary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      surface: Colors.white,
    ),
    useMaterial3: true,
  );
}

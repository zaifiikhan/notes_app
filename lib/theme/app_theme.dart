import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App theme (light + dark) and note card colours.
class AppTheme {
  static const _seed = Color(0xFF6C4CF1);

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF7F7FB),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Color(0xFF1F2430),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _seed,
        foregroundColor: Colors.white,
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF121218),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _seed,
        foregroundColor: Colors.white,
      ),
    );
  }

  /// Pastel colours a user can pick for a note (light / dark variants).
  static const List<Color> noteColorsLight = [
    Color(0xFFFFFFFF),
    Color(0xFFFFF3C4),
    Color(0xFFD9F2E3),
    Color(0xFFDCEEFF),
    Color(0xFFFFE0E6),
    Color(0xFFE9E2FF),
    Color(0xFFFFE8D1),
  ];

  static const List<Color> noteColorsDark = [
    Color(0xFF23232B),
    Color(0xFF4A4020),
    Color(0xFF1F3D2B),
    Color(0xFF1D3550),
    Color(0xFF4A2432),
    Color(0xFF352A5E),
    Color(0xFF4A3220),
  ];

  static Color noteColor(int index, bool isDark) {
    final list = isDark ? noteColorsDark : noteColorsLight;
    return list[index.clamp(0, list.length - 1)];
  }
}

/// Holds the dark-mode setting and persists it with Shared Preferences.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.system);

  static const _key = 'dark_mode';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_key);
    if (isDark != null) {
      value = isDark ? ThemeMode.dark : ThemeMode.light;
    }
  }

  Future<void> toggle(bool isDark) async {
    value = isDark ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, isDark);
  }
}

/// Single shared instance used by main.dart and the home screen.
final themeController = ThemeController();

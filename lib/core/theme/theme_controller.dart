import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple controller to manage app theme state.
/// Persists the selected theme mode to SharedPreferences.
/// Uses singleton pattern so all parts of the app share the same instance.
class ThemeController extends ChangeNotifier {
  static const String _keyThemeMode = 'theme_mode';
  static ThemeController? _instance;

  /// Singleton instance getter.
  static ThemeController get instance {
    _instance ??= ThemeController._();
    return _instance!;
  }

  ThemeController._();

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  /// Initialize theme from stored preference.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt(_keyThemeMode) ?? ThemeMode.system.index;
    _themeMode = ThemeMode.values[index];
    notifyListeners();
  }

  /// Set theme mode and persist.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyThemeMode, mode.index);
    notifyListeners();
  }
}

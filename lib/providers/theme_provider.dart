import 'package:flutter/material.dart';

/// Manages the current theme mode (light / dark) across the app.
///
/// Persists nothing to disk in this version — defaults to dark mode on launch.
/// Could be extended with `SharedPreferences` for persistence.
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;

  /// The current theme mode.
  ThemeMode get themeMode => _themeMode;

  /// Whether the app is currently in dark mode.
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Toggles between light and dark mode.
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    notifyListeners();
  }
}

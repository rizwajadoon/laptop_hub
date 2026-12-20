import 'package:flutter/material.dart';

import 'user_preferences.dart';

/// App-wide light/dark mode, persisted via [UserPreferences] and applied
/// through MaterialApp.themeMode in main.dart. Toggling it in Profile
/// updates the whole app immediately.
class ThemeController {
  static final ValueNotifier<ThemeMode> mode = ValueNotifier<ThemeMode>(
    ThemeMode.light,
  );

  static bool get isDark => mode.value == ThemeMode.dark;

  static Future<void> load() async {
    final dark = await UserPreferences.getDarkMode();
    mode.value = dark ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> setDark(bool dark) async {
    mode.value = dark ? ThemeMode.dark : ThemeMode.light;
    await UserPreferences.saveDarkMode(dark);
  }
}

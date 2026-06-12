import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main.dart');
});

// --- Theme Mode ---

final themeNotifierProvider = NotifierProvider<ThemeNotifier, ThemeMode>(ThemeNotifier.new);

class ThemeNotifier extends Notifier<ThemeMode> {
  static const _themeKey = 'user_theme_preference';

  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString(_themeKey);
    return switch (saved) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await setTheme(newMode);
  }

  Future<void> setTheme(ThemeMode mode) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = mode;
    await prefs.setString(_themeKey, mode.name);
  }
}

// --- Accent Color ---

final accentColorProvider = NotifierProvider<AccentColorNotifier, Color>(AccentColorNotifier.new);

class AccentColorNotifier extends Notifier<Color> {
  static const _accentKey = 'user_accent_color';
  static const Color defaultAccent = Color(0xFF6366F1);

  @override
  Color build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getInt(_accentKey);
    return saved != null ? Color(saved) : defaultAccent;
  }

  Future<void> setAccentColor(Color color) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = color;
    await prefs.setInt(_accentKey, color.toARGB32());
  }
}

const List<Color> availableAccents = [
  Color(0xFF6366F1), // Indigo
  Color(0xFF0891B2), // Teal
  Color(0xFF7C3AED), // Violet
  Color(0xFFDC2626), // Red
  Color(0xFFD97706), // Amber
  Color(0xFF059669), // Emerald
  Color(0xFFDB2777), // Pink
  Color(0xFF1D4ED8), // Blue
];

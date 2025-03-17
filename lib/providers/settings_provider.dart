// settings_provider.dart
import 'package:book_app/enums/theme_modes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_app/models/settings_model.dart';
import 'package:book_app/enums/theme_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends StateNotifier<AppSettings> {
  late final SharedPreferences _prefs;

  SettingsNotifier() : super(AppSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _prefs = await SharedPreferences.getInstance();

    final colorName = _prefs.getString('themeColor') ?? ThemeColor.purple.name;
    final themeColor = ThemeColor.values.firstWhere(
      (color) => color.name == colorName,
      orElse: () => ThemeColor.purple,
    );

    final modeName = _prefs.getString('themeMode') ?? AppThemeMode.system.name;
    final themeMode = AppThemeMode.values.firstWhere(
      (mode) => mode.name == modeName,
      orElse: () => AppThemeMode.system,
    );

    state = AppSettings(themeColor: themeColor, themeMode: themeMode);
  }

  // Save settings to SharedPreferences
  Future<void> _saveSettings() async {
    await _prefs.setString('themeColor', state.themeColor.name);
    await _prefs.setString('themeMode', state.themeMode.name);
  }

  void setThemeColor(ThemeColor color) {
    state = state.copyWith(themeColor: color);
    _saveSettings();
  }

  void setThemeMode(AppThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _saveSettings();
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((
  ref,
) {
  return SettingsNotifier();
});

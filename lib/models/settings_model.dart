// settings_model.dart
import 'package:book_app/enums/theme_colors.dart';
import 'package:book_app/enums/theme_modes.dart';

class AppSettings {
  final ThemeColor themeColor;
  final AppThemeMode themeMode;

  AppSettings({
    // These are defaults
    this.themeColor = ThemeColor.purple,
    this.themeMode = AppThemeMode.system,
  });

  AppSettings copyWith({ThemeColor? themeColor, AppThemeMode? themeMode}) {
    return AppSettings(
      themeColor: themeColor ?? this.themeColor,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

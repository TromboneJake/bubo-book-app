import 'package:book_app/enums/theme_modes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_app/providers/settings_provider.dart';
import 'package:book_app/enums/theme_colors.dart';

class ThemeSettingsWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Column(
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children:
              ThemeColor.values
                  .map(
                    (color) => ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color.color,
                        minimumSize: Size(45, 45),
                        shape: CircleBorder(),
                      ),
                      onPressed: () {
                        ref
                            .read(settingsProvider.notifier)
                            .setThemeColor(color);
                      },
                      child:
                          settings.themeColor == color
                              ? Icon(
                                Icons.check_rounded,
                                color: Colors.white.withAlpha(200),
                              )
                              : null,
                    ),
                  )
                  .toList(),
        ),
        SizedBox(height: 20),
        Wrap(
          spacing: 8,
          children:
              AppThemeMode.values
                  .map(
                    (mode) => ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            settings.themeMode == mode
                                ? Theme.of(context).colorScheme.primary
                                : null,
                      ),
                      onPressed: () {
                        ref.read(settingsProvider.notifier).setThemeMode(mode);
                      },
                      child: Text(
                        mode.name.capitalize(), // Capitalize the mode name
                        style: TextStyle(
                          color:
                              settings.themeMode == mode ? Colors.white : null,
                        ),
                      ),
                    ),
                  )
                  .toList(),
        ),
      ],
    );
  }
}

// Helper extension to capitalize enum names
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}

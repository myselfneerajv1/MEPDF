/// Theme state provider: persists theme choice in Hive.
///
/// Reference: STATE_MANAGEMENT §4.1, UI/UX §2.1
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

final themeProvider = NotifierProvider<ThemeNotifier, AppThemeMode>(
  ThemeNotifier.new,
);

class ThemeNotifier extends Notifier<AppThemeMode> {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  @override
  AppThemeMode build() {
    final saved = _box.get('theme_mode', defaultValue: 'system') as String;
    return _fromString(saved);
  }

  Future<void> setTheme(AppThemeMode mode) async {
    state = mode;
    await _box.put('theme_mode', mode.name);
  }

  Future<void> toggleDark() async {
    final next = switch (state) {
      AppThemeMode.light => AppThemeMode.dark,
      AppThemeMode.dark => AppThemeMode.amoled,
      AppThemeMode.amoled => AppThemeMode.light,
      AppThemeMode.system => AppThemeMode.dark,
    };
    await setTheme(next);
  }

  AppThemeMode _fromString(String value) => switch (value) {
        'light' => AppThemeMode.light,
        'dark' => AppThemeMode.dark,
        'amoled' => AppThemeMode.amoled,
        _ => AppThemeMode.system,
      };
}

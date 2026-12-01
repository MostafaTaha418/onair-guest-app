import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class StoredAppSettings {
  const StoredAppSettings({
    required this.locale,
    required this.themeMode,
    required this.crashReportsEnabled,
  });

  final Locale locale;
  final ThemeMode themeMode;
  final bool crashReportsEnabled;
}

final class AppSettingsStore {
  const AppSettingsStore({
    Future<SharedPreferences> Function()? preferences,
  }) : _preferences = preferences ?? SharedPreferences.getInstance;

  static const localeKey = 'localeCode';
  static const themeModeKey = 'themeMode';

  /// A device preference, not personal data: it survives sign-out.
  static const crashReportsKey = 'crash_reports_enabled';
  final Future<SharedPreferences> Function() _preferences;

  Future<StoredAppSettings> read() async {
    final prefs = await _preferences();
    final localeCode = switch (prefs.getString(localeKey)) {
      'en' => 'en',
      _ => 'ar',
    };
    final theme = switch (prefs.getString(themeModeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return StoredAppSettings(
      locale: Locale(localeCode),
      themeMode: theme,
      crashReportsEnabled: prefs.getBool(crashReportsKey) ?? true,
    );
  }

  Future<void> writeLocale(Locale locale) async {
    await (await _preferences()).setString(localeKey, locale.languageCode);
  }

  Future<void> writeThemeMode(ThemeMode mode) async {
    await (await _preferences()).setString(themeModeKey, mode.name);
  }

  /// Throws when the value was not saved, so the switch can revert.
  // One value, named by the method.
  // ignore: avoid_positional_boolean_parameters
  Future<void> writeCrashReportsEnabled(bool enabled) async {
    final saved = await (await _preferences()).setBool(
      crashReportsKey,
      enabled,
    );
    if (!saved) throw StateError('The crash report preference was not saved');
  }
}

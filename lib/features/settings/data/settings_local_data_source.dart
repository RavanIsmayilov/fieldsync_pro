import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SettingsLocalDataSource {
  SettingsLocalDataSource({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _themeModeKey = 'fs_theme_mode';
  static const String _localeKey = 'fs_locale';
  static const String _backgroundSyncKey = 'fs_background_sync_enabled';

  Future<ThemeMode> readThemeMode() async {
    final String? raw = await _storage.read(key: _themeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) => _storage.write(key: _themeModeKey, value: mode.name);

  Future<Locale> readLocale() async {
    final String? raw = await _storage.read(key: _localeKey);
    return Locale(raw ?? 'en');
  }

  Future<void> saveLocale(Locale locale) => _storage.write(key: _localeKey, value: locale.languageCode);

  Future<bool> readBackgroundSyncEnabled() async {
    final String? raw = await _storage.read(key: _backgroundSyncKey);
    return raw != 'false';
  }

  Future<void> saveBackgroundSyncEnabled(bool enabled) =>
      _storage.write(key: _backgroundSyncKey, value: enabled.toString());
}

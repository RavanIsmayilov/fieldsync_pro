import 'package:fieldsync_pro/core/sync/background_sync_scheduler.dart';
import 'package:fieldsync_pro/features/settings/data/settings_local_data_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<SettingsLocalDataSource> settingsLocalDataSourceProvider =
    Provider<SettingsLocalDataSource>((ref) => SettingsLocalDataSource());

final Provider<BackgroundSyncScheduler> backgroundSyncSchedulerProvider =
    Provider<BackgroundSyncScheduler>((ref) => const BackgroundSyncScheduler());

final NotifierProvider<ThemeModeController, ThemeMode> themeModeControllerProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _restore();
    return ThemeMode.system;
  }

  Future<void> _restore() async {
    final ThemeMode mode = await ref.read(settingsLocalDataSourceProvider).readThemeMode();
    state = mode;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(settingsLocalDataSourceProvider).saveThemeMode(mode);
  }
}

final NotifierProvider<LocaleController, Locale> localeControllerProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    _restore();
    return const Locale('en');
  }

  Future<void> _restore() async {
    final Locale locale = await ref.read(settingsLocalDataSourceProvider).readLocale();
    state = locale;
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await ref.read(settingsLocalDataSourceProvider).saveLocale(locale);
  }
}

final NotifierProvider<BackgroundSyncController, bool> backgroundSyncControllerProvider =
    NotifierProvider<BackgroundSyncController, bool>(BackgroundSyncController.new);

class BackgroundSyncController extends Notifier<bool> {
  @override
  bool build() {
    _restore();
    return true;
  }

  Future<void> _restore() async {
    final bool enabled = await ref.read(settingsLocalDataSourceProvider).readBackgroundSyncEnabled();
    state = enabled;
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await ref.read(settingsLocalDataSourceProvider).saveBackgroundSyncEnabled(enabled);
    final BackgroundSyncScheduler scheduler = ref.read(backgroundSyncSchedulerProvider);
    if (enabled) {
      await scheduler.schedulePeriodic();
    } else {
      await scheduler.cancel();
    }
  }
}

import 'package:shared_preferences/shared_preferences.dart';

import 'app_lock_settings.dart';

abstract interface class AppLockStore {
  Future<AppLockSettings> read();

  Future<void> write(AppLockSettings settings);
}

class MemoryAppLockStore implements AppLockStore {
  AppLockSettings settings = const AppLockSettings();

  @override
  Future<AppLockSettings> read() async => settings;

  @override
  Future<void> write(AppLockSettings settings) async =>
      this.settings = settings;
}

class PreferencesAppLockStore implements AppLockStore {
  PreferencesAppLockStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _enabledKey = 'spendly.app_lock.enabled';
  static const _timeoutKey = 'spendly.app_lock.timeout_seconds';

  final SharedPreferencesAsync _preferences;

  @override
  Future<AppLockSettings> read() async {
    final enabled = await _preferences.getBool(_enabledKey) ?? false;
    final seconds = await _preferences.getInt(_timeoutKey);
    return AppLockSettings(
      enabled: enabled,
      timeout: seconds == null
          ? AppLockSettings.defaultTimeout
          : Duration(seconds: seconds),
    );
  }

  @override
  Future<void> write(AppLockSettings settings) async {
    await _preferences.setBool(_enabledKey, settings.enabled);
    await _preferences.setInt(_timeoutKey, settings.timeout.inSeconds);
  }
}

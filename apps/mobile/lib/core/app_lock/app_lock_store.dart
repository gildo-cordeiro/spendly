import 'package:shared_preferences/shared_preferences.dart';

import 'app_lock_settings.dart';

abstract interface class AppLockStore {
  Future<AppLockSettings> read();

  Future<void> write(AppLockSettings settings);

  Future<bool> invitationShown();

  Future<void> markInvitationShown();
}

class MemoryAppLockStore implements AppLockStore {
  AppLockSettings settings = const AppLockSettings();
  var invited = false;

  @override
  Future<AppLockSettings> read() async => settings;

  @override
  Future<void> write(AppLockSettings settings) async =>
      this.settings = settings;

  @override
  Future<bool> invitationShown() async => invited;

  @override
  Future<void> markInvitationShown() async => invited = true;
}

class PreferencesAppLockStore implements AppLockStore {
  PreferencesAppLockStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _enabledKey = 'spendly.app_lock.enabled';
  static const _invitedKey = 'spendly.app_lock.invited';

  final SharedPreferencesAsync _preferences;

  @override
  Future<AppLockSettings> read() async => AppLockSettings(
    enabled: await _preferences.getBool(_enabledKey) ?? false,
  );

  @override
  Future<void> write(AppLockSettings settings) =>
      _preferences.setBool(_enabledKey, settings.enabled);

  @override
  Future<bool> invitationShown() async =>
      await _preferences.getBool(_invitedKey) ?? false;

  @override
  Future<void> markInvitationShown() => _preferences.setBool(_invitedKey, true);
}

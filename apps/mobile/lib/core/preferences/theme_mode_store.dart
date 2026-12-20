import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ThemeModeStore {
  Future<ThemeMode?> read();

  Future<void> write(ThemeMode mode);
}

class PreferencesThemeModeStore implements ThemeModeStore {
  PreferencesThemeModeStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'spendly.theme_mode';

  final SharedPreferencesAsync _preferences;

  @override
  Future<ThemeMode?> read() async {
    final name = await _preferences.getString(_key);
    return ThemeMode.values.asNameMap()[name];
  }

  @override
  Future<void> write(ThemeMode mode) => _preferences.setString(_key, mode.name);
}

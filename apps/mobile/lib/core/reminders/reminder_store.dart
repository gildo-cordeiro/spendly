import 'package:shared_preferences/shared_preferences.dart';

import 'reminder_settings.dart';

abstract interface class ReminderStore {
  Future<ReminderSettings> read();

  Future<void> write(ReminderSettings settings);
}

class PreferencesReminderStore implements ReminderStore {
  PreferencesReminderStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _enabledKey = 'spendly.reminder.enabled';
  static const _hourKey = 'spendly.reminder.hour';
  static const _minuteKey = 'spendly.reminder.minute';
  static const _frequencyKey = 'spendly.reminder.frequency';

  final SharedPreferencesAsync _preferences;

  @override
  Future<ReminderSettings> read() async {
    const defaults = ReminderSettings();
    final hour = await _preferences.getInt(_hourKey);
    final minute = await _preferences.getInt(_minuteKey);
    final frequency = await _preferences.getString(_frequencyKey);
    return ReminderSettings(
      enabled: await _preferences.getBool(_enabledKey) ?? defaults.enabled,
      hour: hour != null && hour >= 0 && hour < 24 ? hour : defaults.hour,
      minute: minute != null && minute >= 0 && minute < 60
          ? minute
          : defaults.minute,
      frequency:
          ReminderFrequency.values.asNameMap()[frequency] ?? defaults.frequency,
    );
  }

  @override
  Future<void> write(ReminderSettings settings) async {
    await _preferences.setBool(_enabledKey, settings.enabled);
    await _preferences.setInt(_hourKey, settings.hour);
    await _preferences.setInt(_minuteKey, settings.minute);
    await _preferences.setString(_frequencyKey, settings.frequency.name);
  }
}

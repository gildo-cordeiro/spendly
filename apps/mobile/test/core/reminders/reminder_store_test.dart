import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:spendly/core/reminders/reminder_settings.dart';
import 'package:spendly/core/reminders/reminder_store.dart';

void main() {
  late PreferencesReminderStore store;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = PreferencesReminderStore(SharedPreferencesAsync());
  });

  test('sem nada guardado devolve o padrão', () async {
    expect(await store.read(), const ReminderSettings());
  });

  test('guarda e lê as configurações', () async {
    const settings = ReminderSettings(
      enabled: true,
      hour: 9,
      minute: 30,
      frequency: ReminderFrequency.weekly,
      reviewHour: 21,
      reviewMinute: 15,
    );
    await store.write(settings);

    expect(await store.read(), settings);
  });
}

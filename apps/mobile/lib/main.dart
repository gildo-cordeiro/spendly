import 'dart:async';
import 'dart:io' show Platform;

import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/api/api_client.dart';
import 'core/auth/auth_repository.dart';
import 'core/auth/refresh_token_store.dart';
import 'core/couple_alerts/push_messaging.dart';
import 'core/date/reference_month.dart';
import 'core/notification_import/notification_import_service.dart';
import 'core/notification_import/notification_import_store.dart';
import 'core/notification_import/notification_source.dart';
import 'core/preferences/theme_mode_store.dart';
import 'core/quick_entry/quick_entry_source.dart';
import 'core/reminders/reminder_scheduler.dart';
import 'core/reminders/reminder_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeModeStore = PreferencesThemeModeStore();
  final themeMode = await themeModeStore.read().catchError((_) => null);
  final reminderStore = PreferencesReminderStore();
  final reminderScheduler = LocalNotificationsScheduler();
  await reminderStore
      .read()
      .then(reminderScheduler.schedule)
      .catchError((_) {});
  final pushMessaging = await FirebasePushMessaging.create();
  runApp(
    SpendlyApp(
      initialMonth: ReferenceMonth.fromDate(DateTime.now()),
      authRepository: AuthRepository(
        apiClient: ApiClient(),
        tokenStore: const SecureRefreshTokenStore(),
      ),
      themeModeStore: themeModeStore,
      reminderStore: reminderStore,
      reminderScheduler: reminderScheduler,
      notificationImport: Platform.isAndroid
          ? NotificationImportService(
              source: const AndroidNotificationSource(),
              store: PreferencesNotificationImportStore(),
              onPendingChanged: (count) => unawaited(
                (count > 0
                        ? reminderStore.read().then(
                            (settings) => reminderScheduler.scheduleReview(
                              settings.reviewHour,
                              settings.reviewMinute,
                            ),
                          )
                        : reminderScheduler.cancelReview())
                    .catchError((_) {}),
              ),
            )
          : null,
      quickEntry: Platform.isAndroid ? AndroidQuickEntrySource() : null,
      pushMessaging: pushMessaging,
      initialThemeMode: themeMode ?? ThemeMode.system,
    ),
  );
}

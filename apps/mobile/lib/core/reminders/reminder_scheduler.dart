import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_settings.dart';

abstract interface class ReminderScheduler {
  /// Dispara quando o usuário toca num lembrete com o app em segundo plano.
  Stream<void> get taps;

  /// Se o app foi aberto ao tocar num lembrete.
  Future<bool> launchedByReminder();

  /// Pede a permissão de notificação (Android 13+). Devolve se foi concedida.
  Future<bool> requestPermission();

  Future<bool> hasPermission();

  Future<void> schedule(ReminderSettings settings);

  Future<void> cancel();

  /// Dispara quando o usuário toca no aviso de compras do banco para revisar.
  Stream<void> get reviewTaps;

  Future<bool> launchedByReview();

  /// Avisa, uma única vez, na próxima [hour]:[minute], que há compras do banco
  /// para revisar.
  Future<void> scheduleReview(int hour, int minute);

  Future<void> cancelReview();
}

class LocalNotificationsScheduler implements ReminderScheduler {
  LocalNotificationsScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const title = 'Spendly';
  static const body =
      'Não esqueça de registrar suas despesas de hoje no Spendly.';

  static const _channelId = 'expense_reminders';
  static const _dailyId = 1;
  static const _reviewId = 21;
  static const _reviewPayload = 'review';
  static const _weekdayIds = [11, 12, 13, 14, 15];
  static const _weeklyWeekday = DateTime.sunday;

  final FlutterLocalNotificationsPlugin _plugin;
  final _taps = StreamController<void>.broadcast();
  final _reviewTaps = StreamController<void>.broadcast();
  Future<void>? _initialization;

  @override
  Stream<void> get taps => _taps.stream;

  @override
  Stream<void> get reviewTaps => _reviewTaps.stream;

  Future<void> _ensureInitialized() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Fortaleza'));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) =>
          (response.payload == _reviewPayload ? _reviewTaps : _taps).add(null),
    );
  }

  @override
  Future<bool> launchedByReminder() async {
    await _ensureInitialized();
    final details = await _plugin.getNotificationAppLaunchDetails();
    return (details?.didNotificationLaunchApp ?? false) &&
        details?.notificationResponse?.payload != _reviewPayload;
  }

  @override
  Future<bool> launchedByReview() async {
    await _ensureInitialized();
    final details = await _plugin.getNotificationAppLaunchDetails();
    return (details?.didNotificationLaunchApp ?? false) &&
        details?.notificationResponse?.payload == _reviewPayload;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> hasPermission() async {
    await _ensureInitialized();
    return await _android?.areNotificationsEnabled() ?? true;
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    return await _android?.requestNotificationsPermission() ?? true;
  }

  @override
  Future<void> cancel() async {
    await _ensureInitialized();
    for (final id in [_dailyId, ..._weekdayIds]) {
      await _plugin.cancel(id: id);
    }
  }

  @override
  Future<void> schedule(ReminderSettings settings) async {
    await cancel();
    final reviewPending = (await _plugin.pendingNotificationRequests()).any(
      (request) => request.id == _reviewId,
    );
    if (reviewPending) {
      await scheduleReview(settings.reviewHour, settings.reviewMinute);
    }
    if (!settings.enabled) return;
    switch (settings.frequency) {
      case ReminderFrequency.daily:
        await _scheduleAt(_dailyId, settings, null);
      case ReminderFrequency.weekdays:
        for (var i = 0; i < _weekdayIds.length; i++) {
          await _scheduleAt(_weekdayIds[i], settings, DateTime.monday + i);
        }
      case ReminderFrequency.weekly:
        await _scheduleAt(_dailyId, settings, _weeklyWeekday);
    }
  }

  @override
  Future<void> scheduleReview(int hour, int minute) async {
    await _ensureInitialized();
    await _plugin.zonedSchedule(
      id: _reviewId,
      title: title,
      body: 'Você tem compras do banco para revisar no Spendly.',
      payload: _reviewPayload,
      scheduledDate: _nextOccurrence(
        ReminderSettings(hour: hour, minute: minute),
        null,
      ),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Lembretes de despesas',
          channelDescription:
              'Lembra de registrar as despesas do dia no Spendly.',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancelReview() async {
    await _ensureInitialized();
    await _plugin.cancel(id: _reviewId);
  }

  Future<void> _scheduleAt(int id, ReminderSettings settings, int? weekday) {
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextOccurrence(settings, weekday),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Lembretes de despesas',
          channelDescription:
              'Lembra de registrar as despesas do dia no Spendly.',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: weekday == null
          ? DateTimeComponents.time
          : DateTimeComponents.dayOfWeekAndTime,
    );
  }

  tz.TZDateTime _nextOccurrence(ReminderSettings settings, int? weekday) {
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      settings.hour,
      settings.minute,
    );
    while (next.isBefore(now) || (weekday != null && next.weekday != weekday)) {
      next = next.add(const Duration(days: 1));
    }
    return next;
  }
}

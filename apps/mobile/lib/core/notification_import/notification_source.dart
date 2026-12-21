import 'package:notification_listener_service/notification_event.dart';
import 'package:notification_listener_service/notification_listener_service.dart';

import 'bank_notification.dart';

abstract interface class NotificationSource {
  Future<bool> hasPermission();

  Future<bool> requestPermission();

  Stream<BankNotification> get notifications;

  Future<List<BankNotification>> activeNotifications();
}

class AndroidNotificationSource implements NotificationSource {
  const AndroidNotificationSource();

  @override
  Future<bool> hasPermission() =>
      NotificationListenerService.isPermissionGranted();

  @override
  Future<bool> requestPermission() =>
      NotificationListenerService.requestPermission();

  @override
  Stream<BankNotification> get notifications => NotificationListenerService
      .notificationsStream
      .where((event) => !event.hasRemoved && !event.onGoing)
      .map(_toNotification);

  @override
  Future<List<BankNotification>> activeNotifications() async {
    final events = await NotificationListenerService.getActiveNotifications();
    return [
      for (final event in events)
        if (!event.onGoing) _toNotification(event),
    ];
  }

  BankNotification _toNotification(ServiceNotificationEvent event) {
    return BankNotification(
      packageName: event.packageName,
      title: event.title,
      text: event.content,
      postedAt: DateTime.fromMillisecondsSinceEpoch(event.timestamp),
    );
  }
}

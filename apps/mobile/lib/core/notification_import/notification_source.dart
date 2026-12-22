import 'package:flutter/services.dart';

import 'bank_notification.dart';

abstract interface class NotificationSource {
  Future<bool> hasPermission();

  Future<bool> requestPermission();

  Future<void> setPackages(Set<String> packageNames);

  /// Devolve e esvazia o que o serviço nativo guardou, mais as notificações
  /// ainda na bandeja, só dos pacotes definidos em [setPackages].
  Future<List<BankNotification>> drain();
}

class AndroidNotificationSource implements NotificationSource {
  const AndroidNotificationSource();

  static const _channel = MethodChannel('app.spendly/notification_import');

  @override
  Future<bool> hasPermission() async =>
      await _channel.invokeMethod<bool>('hasPermission') ?? false;

  @override
  Future<bool> requestPermission() async {
    await _channel.invokeMethod<void>('requestPermission');
    return hasPermission();
  }

  @override
  Future<void> setPackages(Set<String> packageNames) {
    return _channel.invokeMethod<void>('setPackages', {
      'packages': packageNames.toList(),
    });
  }

  @override
  Future<List<BankNotification>> drain() async {
    final items =
        await _channel.invokeListMethod<Map<Object?, Object?>>('drain') ??
        const [];
    return [
      for (final item in items)
        BankNotification(
          packageName: item['packageName']! as String,
          title: item['title']! as String,
          text: item['text']! as String,
          postedAt: DateTime.fromMillisecondsSinceEpoch(
            item['postedAt']! as int,
          ),
        ),
    ];
  }
}

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

abstract interface class PushMessaging {
  /// Falso quando o APK saiu sem a configuração do Firebase.
  bool get available;

  Future<bool> hasPermission();

  /// Pede a permissão de notificações (Android 13+). Devolve se foi concedida.
  Future<bool> requestPermission();

  Future<String?> token();

  Stream<String> get tokenRefreshes;

  /// Dispara quando o usuário toca num aviso com o app em segundo plano.
  Stream<void> get taps;

  /// Se o app foi aberto ao tocar num aviso, estando fechado.
  Future<bool> launchedByPush();
}

class UnavailablePushMessaging implements PushMessaging {
  const UnavailablePushMessaging();

  @override
  bool get available => false;

  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenRefreshes => const Stream.empty();

  @override
  Stream<void> get taps => const Stream.empty();

  @override
  Future<bool> launchedByPush() async => false;
}

class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging._(this._messaging);

  static const channelId = 'couple_alerts';

  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _senderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

  static bool get configured =>
      _apiKey.isNotEmpty &&
      _appId.isNotEmpty &&
      _senderId.isNotEmpty &&
      _projectId.isNotEmpty;

  /// Liga o Firebase só se o APK foi construído com a configuração; do
  /// contrário devolve um [PushMessaging] indisponível.
  static Future<PushMessaging> create() async {
    if (!configured) return const UnavailablePushMessaging();
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: _apiKey,
          appId: _appId,
          messagingSenderId: _senderId,
          projectId: _projectId,
        ),
      );
      await FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              channelId,
              'Avisos do casal',
              description: 'Avisa quando o seu par lança algo no perfil Casal.',
              importance: Importance.high,
            ),
          );
      return FirebasePushMessaging._(FirebaseMessaging.instance);
    } on Exception {
      return const UnavailablePushMessaging();
    }
  }

  final FirebaseMessaging _messaging;

  @override
  bool get available => true;

  @override
  Future<bool> hasPermission() async {
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  @override
  Future<String?> token() => _messaging.getToken();

  @override
  Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;

  @override
  Stream<void> get taps => FirebaseMessaging.onMessageOpenedApp;

  @override
  Future<bool> launchedByPush() async =>
      await _messaging.getInitialMessage() != null;
}

import 'dart:async';

import 'couple_alerts_repository.dart';
import 'push_messaging.dart';

/// Mantém o token do FCM deste aparelho registrado na API enquanto há sessão.
class CoupleAlertsService {
  CoupleAlertsService(this._repository, this._messaging);

  final CoupleAlertsRepository _repository;
  final PushMessaging _messaging;
  StreamSubscription<String>? _refreshes;

  bool get available => _messaging.available;

  Future<bool> hasPermission() => _messaging.hasPermission();

  /// Registra o aparelho se a permissão já foi concedida; nunca pede nada.
  Future<void> sync() async {
    if (!_messaging.available) return;
    try {
      if (!await _messaging.hasPermission()) return;
      await _register();
    } on Exception {
      return;
    }
  }

  /// Pede a permissão e registra o aparelho. Devolve se ficou registrado.
  Future<bool> enable() async {
    if (!_messaging.available) return false;
    if (!await _messaging.requestPermission()) return false;
    await _register();
    return true;
  }

  /// Tira este aparelho dos avisos do usuário que está saindo.
  Future<void> disconnect() async {
    await _refreshes?.cancel();
    _refreshes = null;
    if (!_messaging.available) return;
    try {
      final token = await _messaging.token();
      if (token != null) await _repository.unregisterDevice(token);
    } on Exception {
      return;
    }
  }

  Future<void> _register() async {
    final token = await _messaging.token();
    if (token != null) await _repository.registerDevice(token);
    _refreshes ??= _messaging.tokenRefreshes.listen(
      (token) => unawaited(
        _repository.registerDevice(token).catchError((Object _) {}),
      ),
    );
  }
}

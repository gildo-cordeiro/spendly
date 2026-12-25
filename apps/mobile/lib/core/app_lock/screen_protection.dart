import 'package:flutter/services.dart';

abstract interface class ScreenProtection {
  Future<void> setSecure({required bool secure});
}

class NoScreenProtection implements ScreenProtection {
  const NoScreenProtection();

  @override
  Future<void> setSecure({required bool secure}) async {}
}

/// Esconde o conteúdo em "apps recentes" e impede capturas de tela.
class AndroidScreenProtection implements ScreenProtection {
  const AndroidScreenProtection();

  static const _channel = MethodChannel('app.spendly/screen_protection');

  @override
  Future<void> setSecure({required bool secure}) async {
    try {
      await _channel.invokeMethod<void>('setSecure', {'secure': secure});
    } on PlatformException {
      return;
    }
  }
}

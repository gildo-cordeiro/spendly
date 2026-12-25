import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

abstract interface class DeviceAuthenticator {
  /// Falso quando o aparelho não tem biometria nem bloqueio de tela.
  Future<bool> isSupported();

  Future<bool> authenticate(String reason);
}

class UnavailableDeviceAuthenticator implements DeviceAuthenticator {
  const UnavailableDeviceAuthenticator();

  @override
  Future<bool> isSupported() async => false;

  @override
  Future<bool> authenticate(String reason) async => false;
}

/// Biometria do aparelho com PIN, padrão ou senha do próprio celular como
/// alternativa; o app não guarda nenhum segredo.
class LocalDeviceAuthenticator implements DeviceAuthenticator {
  LocalDeviceAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason);
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}

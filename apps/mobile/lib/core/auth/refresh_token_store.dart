import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class RefreshTokenStore {
  Future<String?> read();

  Future<void> write(String token);

  Future<void> clear();
}

/// Uma chave do Keystore invalidada ou corrompida (caso conhecido no Android) não pode travar
/// o app: a leitura falha como "sem sessão" e o token é descartado.
class SecureRefreshTokenStore implements RefreshTokenStore {
  const SecureRefreshTokenStore([this._storage = const FlutterSecureStorage()]);

  static const _key = 'spendly.refresh_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } on PlatformException {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(String token) async {
    try {
      await _storage.write(key: _key, value: token);
    } on PlatformException {
      await clear();
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.deleteAll();
    } on PlatformException {
      return;
    }
  }
}

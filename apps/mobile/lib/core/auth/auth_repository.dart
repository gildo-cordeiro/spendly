import 'dart:async';

import 'package:dio/dio.dart';
import 'package:spendly_api/spendly_api.dart';

import '../api/api_client.dart';
import '../api/api_failure.dart';
import 'refresh_token_store.dart';

typedef AuthorizedRequest<T> = Future<Response<T>> Function(
  SpendlyApi api,
  Map<String, dynamic> headers,
);

/// Sessão do app: access token só em memória e refresh token no [RefreshTokenStore].
///
/// [userChanges] avisa quem está logado: o usuário a cada login ou renovação e `null` quando
/// a sessão acaba, inclusive quando a API recusa o refresh token.
class AuthRepository {
  AuthRepository({
    required this._apiClient,
    required this._tokenStore,
    this._deviceName = 'App Android',
    this._now = DateTime.now,
  });

  static const _expiryMargin = Duration(seconds: 30);

  final ApiClient _apiClient;
  final RefreshTokenStore _tokenStore;
  final String _deviceName;
  final DateTime Function() _now;
  final _userChanges = StreamController<User?>.broadcast();

  String? _accessToken;
  DateTime? _accessTokenExpiresAt;
  Future<AuthTokens>? _pendingRefresh;

  /// Muda a cada login e logout; respostas que chegam depois disso são descartadas para não
  /// reabrir uma sessão encerrada.
  var _generation = 0;

  Stream<User?> get userChanges => _userChanges.stream;

  /// Retoma a sessão guardada. Lança [ApiFailure] só quando não deu para falar com a API.
  Future<void> restore() async {
    if (await _tokenStore.read() == null) {
      _userChanges.add(null);
      return;
    }
    try {
      await _refresh();
    } on UnauthorizedFailure {
      return;
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    final generation = ++_generation;
    final tokens = await _apiClient.call(
      (api) => api.getAuthApi().login(
        loginRequest: LoginRequest(
          (b) => b
            ..email = email
            ..password = password
            ..deviceName = _deviceName,
        ),
      ),
    );
    await _accept(tokens, generation);
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _apiClient.call(
      (api) => api.getAuthApi().register(
        registerRequest: RegisterRequest(
          (b) => b
            ..name = name
            ..email = email
            ..password = password,
        ),
      ),
    );
  }

  Future<void> resendVerificationEmail(String email) {
    return _apiClient.call(
      (api) => api.getAuthApi().resendVerificationEmail(
        resendVerificationRequest: ResendVerificationRequest(
          (b) => b..email = email,
        ),
      ),
    );
  }

  Future<void> requestPasswordReset(String email) {
    return _apiClient.call(
      (api) => api.getAuthApi().requestPasswordReset(
        passwordResetRequest: PasswordResetRequest((b) => b..email = email),
      ),
    );
  }

  Future<void> confirmPasswordReset({
    required String token,
    required String newPassword,
  }) {
    return _apiClient.call(
      (api) => api.getAuthApi().confirmPasswordReset(
        confirmPasswordResetRequest: ConfirmPasswordResetRequest(
          (b) => b
            ..token = token
            ..newPassword = newPassword,
        ),
      ),
    );
  }

  Future<User> reloadAccount() async {
    final generation = _generation;
    final user = await authorized(
      (api, headers) => api.getAccountApi().getAccount(headers: headers),
    );
    if (generation != _generation) {
      throw const UnauthorizedFailure();
    }
    _userChanges.add(user);
    return user;
  }

  Future<void> updateName(String name) async {
    final generation = _generation;
    final user = await authorized(
      (api, headers) => api.getAccountApi().updateAccount(
        updateAccountRequest: UpdateAccountRequest((b) => b..name = name),
        headers: headers,
      ),
    );
    if (generation != _generation) {
      throw const UnauthorizedFailure();
    }
    _userChanges.add(user);
  }

  /// Troca a senha; a API encerra as sessões dos outros aparelhos e mantém esta.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await authorized(
      (api, headers) => api.getAccountApi().changePassword(
        changePasswordRequest: ChangePasswordRequest(
          (b) => b
            ..currentPassword = currentPassword
            ..newPassword = newPassword,
        ),
        headers: headers,
      ),
    );
  }

  /// Encerra a sessão no aparelho na hora e avisa a API em seguida; sem rede, a sessão
  /// remota expira sozinha.
  Future<void> signOut() async {
    _generation++;
    _accessToken = null;
    _accessTokenExpiresAt = null;
    await _pendingRefresh?.then<void>((_) {}, onError: (Object _) {});
    final refreshToken = await _tokenStore.read();
    await _endSession();
    if (refreshToken == null) {
      return;
    }
    try {
      await _apiClient.call(
        (api) => api.getAuthApi().logout(
          refreshTokenRequest: RefreshTokenRequest(
            (b) => b..refreshToken = refreshToken,
          ),
        ),
      );
    } on ApiFailure {
      return;
    }
  }

  /// Executa uma chamada autenticada; em 401 renova a sessão e tenta mais uma vez.
  Future<T> authorized<T>(AuthorizedRequest<T> request) async {
    final token = await _validAccessToken();
    try {
      return await _apiClient.call((api) => request(api, _bearer(token)));
    } on UnauthorizedFailure {
      final current = _accessToken;
      final renewed = current != null && current != token
          ? current
          : (await _refresh()).accessToken;
      return _apiClient.call((api) => request(api, _bearer(renewed)));
    }
  }

  Future<void> dispose() => _userChanges.close();

  Future<String> _validAccessToken() async {
    final token = _accessToken;
    final expiresAt = _accessTokenExpiresAt;
    if (token != null &&
        expiresAt != null &&
        expiresAt.subtract(_expiryMargin).isAfter(_now())) {
      return token;
    }
    return (await _refresh()).accessToken;
  }

  /// Cada refresh token vale uma vez e reusar um já trocado encerra a sessão (ADR 0009),
  /// então chamadas simultâneas esperam a mesma renovação.
  Future<AuthTokens> _refresh() {
    return _pendingRefresh ??= _performRefresh().whenComplete(
      () => _pendingRefresh = null,
    );
  }

  Future<AuthTokens> _performRefresh() async {
    final generation = _generation;
    final refreshToken = await _tokenStore.read();
    if (refreshToken == null) {
      await _endSessionOf(generation);
      throw const UnauthorizedFailure();
    }
    final AuthTokens tokens;
    try {
      tokens = await _apiClient.call(
        (api) => api.getAuthApi().refreshTokens(
          refreshTokenRequest: RefreshTokenRequest(
            (b) => b..refreshToken = refreshToken,
          ),
        ),
      );
    } on UnauthorizedFailure {
      await _endSessionOf(generation);
      rethrow;
    }
    await _accept(tokens, generation);
    return tokens;
  }

  Future<void> _accept(AuthTokens tokens, int generation) async {
    if (generation != _generation) {
      throw const UnauthorizedFailure();
    }
    await _tokenStore.write(tokens.refreshToken);
    if (generation != _generation) {
      throw const UnauthorizedFailure();
    }
    _accessToken = tokens.accessToken;
    _accessTokenExpiresAt = tokens.accessTokenExpiresAt;
    _userChanges.add(tokens.user);
  }

  Future<void> _endSessionOf(int generation) async {
    if (generation == _generation) {
      await _endSession();
    }
  }

  Future<void> _endSession() async {
    _generation++;
    _accessToken = null;
    _accessTokenExpiresAt = null;
    await _tokenStore.clear();
    _userChanges.add(null);
  }

  static Map<String, dynamic> _bearer(String token) => {
    'Authorization': 'Bearer $token',
  };
}

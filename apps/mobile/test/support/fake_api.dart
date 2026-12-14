import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:spendly/core/api/api_client.dart';
import 'package:spendly/core/auth/auth_repository.dart';
import 'package:spendly/core/auth/refresh_token_store.dart';

typedef FakeReply = FutureOr<(int, Object?)> Function(RequestOptions request);

/// API falsa no adaptador do Dio: exercita o cliente gerado sem rede.
class FakeApi implements HttpClientAdapter {
  final routes = <String, FakeReply>{};
  final requests = <RequestOptions>[];

  void on(String route, FakeReply reply) => routes[route] = reply;

  void offline(String route) => routes[route] = (request) =>
      throw DioException.connectionError(
        requestOptions: request,
        reason: 'offline',
      );

  List<RequestOptions> requestsTo(String route) => [
    for (final request in requests)
      if ('${request.method} ${request.path}' == route) request,
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = routes['${options.method} ${options.path}'];
    final (status, body) = reply == null
        ? (404, problem(404, 'NOT_FOUND'))
        : await reply(options);
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [
          status >= 400 ? 'application/problem+json' : 'application/json',
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class MemoryTokenStore implements RefreshTokenStore {
  MemoryTokenStore([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

ApiClient fakeClient(FakeApi api) => ApiClient.withDio(
  Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = api,
);

AuthRepository fakeRepository(
  FakeApi api,
  MemoryTokenStore store, {
  DateTime Function()? now,
}) => AuthRepository(
  apiClient: fakeClient(api),
  tokenStore: store,
  now: now ?? () => DateTime.utc(2026, 12, 14, 12),
);

Map<String, Object?> userJson({
  String name = 'Gildo Cordeiro',
  String email = 'gildo@example.com',
  bool emailVerified = true,
}) => {
  'id': '6f1c9a52-1d2b-4b7e-9f1e-0a6c2c1d3e4f',
  'name': name,
  'email': email,
  'emailVerified': emailVerified,
};

Map<String, Object?> tokensJson({
  String accessToken = 'access-1',
  String refreshToken = 'refresh-1',
  DateTime? accessTokenExpiresAt,
  Map<String, Object?>? user,
}) => {
  'accessToken': accessToken,
  'accessTokenExpiresAt':
      (accessTokenExpiresAt ?? DateTime.utc(2026, 12, 14, 12, 15))
          .toIso8601String(),
  'refreshToken': refreshToken,
  'refreshTokenExpiresAt': DateTime.utc(2027, 1, 13).toIso8601String(),
  'tokenType': 'Bearer',
  'user': user ?? userJson(),
};

Map<String, Object?> problem(int status, String code, [String? detail]) => {
  'type': 'urn:spendly:problem:${code.toLowerCase()}',
  'title': code,
  'status': status,
  'code': code,
  'detail': ?detail,
};

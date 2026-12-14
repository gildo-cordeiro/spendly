import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/api/api_client.dart';
import 'package:spendly/core/api/api_failure.dart';
import 'package:spendly_api/spendly_api.dart';

void main() {
  group('ApiClient.call', () {
    test('devolve o corpo quando a API responde 2xx', () async {
      final client = _clientReplying(200, {'ok': true});

      final data = await client.call((api) => api.dio.get<Object?>('/v1/x'));

      expect(data, {'ok': true});
    });

    test('traduz validação em ValidationFailure com erros por campo', () async {
      final client = _clientReplying(400, {
        'type': 'urn:spendly:problem:validation-failed',
        'title': 'Dados inválidos',
        'status': 400,
        'detail': 'Um ou mais campos estão inválidos.',
        'code': 'VALIDATION_FAILED',
        'errors': [
          {'field': 'description', 'message': 'não deve estar em branco'},
          {'field': 'description', 'message': 'tamanho máximo 120'},
          {'field': null, 'message': 'período inválido'},
        ],
      });

      final failure = await _failureOf(client);

      expect(failure, isA<ValidationFailure>());
      final validation = failure as ValidationFailure;
      expect(validation.message, 'Um ou mais campos estão inválidos.');
      expect(validation.fieldErrors, {
        'description': ['não deve estar em branco', 'tamanho máximo 120'],
        null: ['período inválido'],
      });
    });

    test('mantém o code e o detalhe de erros de negócio', () async {
      final client = _clientReplying(404, {
        'type': 'urn:spendly:problem:not-found',
        'title': 'Não encontrado',
        'status': 404,
        'detail': 'Despesa não encontrada.',
        'code': 'NOT_FOUND',
      });

      final failure = await _failureOf(client) as RequestFailure;

      expect(failure.code, ErrorCode.NOT_FOUND);
      expect(failure.message, 'Despesa não encontrada.');
    });

    test('code desconhecido não quebra a leitura do erro', () async {
      final client = _clientReplying(409, {
        'type': 'urn:spendly:problem:novo',
        'title': 'Novo',
        'status': 409,
        'detail': 'Explicação vinda da API.',
        'code': 'CODIGO_NOVO',
      });

      final failure = await _failureOf(client) as RequestFailure;

      expect(failure.code, isNull);
      expect(failure.message, 'Explicação vinda da API.');
    });

    test('401 vira UnauthorizedFailure', () async {
      final failure = await _failureOf(
        _clientReplying(401, {'code': 'UNAUTHORIZED'}),
      );

      expect(failure, isA<UnauthorizedFailure>());
    });

    test('401 de login traz a mensagem de credenciais da API', () async {
      final failure = await _failureOf(
        _clientReplying(401, {
          'type': 'urn:spendly:problem:invalid-credentials',
          'title': 'Login inválido',
          'status': 401,
          'code': 'INVALID_CREDENTIALS',
          'detail': 'E-mail ou senha incorretos.',
        }),
      );

      expect(
        failure,
        isA<UnauthorizedFailure>()
            .having((f) => f.message, 'message', 'E-mail ou senha incorretos.')
            .having((f) => f.code, 'code', ErrorCode.INVALID_CREDENTIALS),
      );
    });

    test('403 vira ForbiddenFailure', () async {
      final failure = await _failureOf(
        _clientReplying(403, {'code': 'FORBIDDEN'}),
      );

      expect(failure, isA<ForbiddenFailure>());
    });

    test('5xx vira ServerFailure sem expor detalhes', () async {
      final failure = await _failureOf(_clientReplying(500, 'stack trace'));

      expect(failure, isA<ServerFailure>());
    });

    test('resposta 2xx fora do contrato vira ServerFailure', () async {
      final client = _clientReplying(200, 'texto');
      final options = RequestOptions(path: '/v1/x');

      final failure = await _failureOf(
        client,
        (api) => throw DioException(
          requestOptions: options,
          response: Response<Object?>(requestOptions: options, statusCode: 200),
        ),
      );

      expect(failure, isA<ServerFailure>());
    });

    test('falta de conexão vira NetworkFailure', () async {
      final dio = Dio()..httpClientAdapter = _OfflineAdapter();
      final client = ApiClient.withDio(dio);

      final failure = await _failureOf(client);

      expect(failure, isA<NetworkFailure>());
    });
  });
}

Future<ApiFailure> _failureOf(
  ApiClient client, [
  Future<Response<Object?>> Function(SpendlyApi api)? request,
]) async {
  try {
    await client.call(request ?? (api) => api.dio.get<Object?>('/v1/x'));
  } on ApiFailure catch (failure) {
    return failure;
  }
  fail('esperava uma ApiFailure');
}

ApiClient _clientReplying(int status, Object body) {
  final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
    ..httpClientAdapter = _FakeAdapter(status, body);
  return ApiClient.withDio(dio);
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body);

  final int status;
  final Object body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isJson = body is Map || body is List;
    return ResponseBody.fromString(
      isJson ? jsonEncode(body) : body.toString(),
      status,
      headers: {
        Headers.contentTypeHeader: [
          isJson ? 'application/problem+json' : 'text/plain',
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _OfflineAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'offline',
    );
  }

  @override
  void close({bool force = false}) {}
}

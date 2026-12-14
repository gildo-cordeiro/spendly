import 'package:dio/dio.dart';
import 'package:spendly_api/spendly_api.dart';

import 'api_config.dart';
import 'api_failure.dart';

/// Ponto único de acesso à API: configura o cliente gerado e traduz erros em [ApiFailure].
class ApiClient {
  ApiClient({String baseUrl = apiBaseUrl})
    : this.withDio(
        Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
          ),
        ),
      );

  ApiClient.withDio(Dio dio) : api = SpendlyApi(dio: dio);

  final SpendlyApi api;

  /// Executa [request] e lança [ApiFailure] em qualquer erro de rede ou da API.
  Future<T> call<T>(
    Future<Response<T>> Function(SpendlyApi api) request,
  ) async {
    final Response<T> response;
    try {
      response = await request(api);
    } on DioException catch (error) {
      throw failureFrom(error);
    }
    final data = response.data;
    if (data is! T) {
      throw const ServerFailure();
    }
    return data;
  }
}

ApiFailure failureFrom(DioException error) {
  final response = error.response;
  if (response == null) {
    return const NetworkFailure();
  }
  final status = response.statusCode ?? 0;
  // 2xx com erro vem de uma resposta que não bateu com o contrato.
  if (status >= 500 || (status >= 200 && status < 300)) {
    return const ServerFailure();
  }

  final problem = _parseProblem(response.data);
  final detail = problem?.detail ?? _rawDetail(response.data);
  if (status == 401) {
    return switch ((problem?.code, detail)) {
      (ErrorCode.INVALID_CREDENTIALS, final String detail) =>
        UnauthorizedFailure(detail, ErrorCode.INVALID_CREDENTIALS),
      (final code, _) => UnauthorizedFailure(
        const UnauthorizedFailure().message,
        code,
      ),
    };
  }
  if (status == 403) {
    return ForbiddenFailure(detail ?? const ForbiddenFailure().message);
  }
  final message =
      detail ?? 'Não foi possível concluir a operação. Tente de novo.';
  if (problem?.code == ErrorCode.VALIDATION_FAILED) {
    final fieldErrors = <String?, List<String>>{};
    for (final violation in problem!.errors ?? <FieldViolation>[]) {
      fieldErrors.putIfAbsent(violation.field, () => []).add(violation.message);
    }
    return ValidationFailure(message, fieldErrors);
  }
  return RequestFailure(message, problem?.code);
}

ApiProblem? _parseProblem(Object? data) {
  if (data is! Map<String, dynamic>) {
    return null;
  }
  try {
    return standardSerializers.deserializeWith(ApiProblem.serializer, data);
  } on Object {
    // Um code novo na API, ainda desconhecido por esta versão do app, cai aqui.
    return null;
  }
}

String? _rawDetail(Object? data) => switch (data) {
  {'detail': final String detail} => detail,
  _ => null,
};

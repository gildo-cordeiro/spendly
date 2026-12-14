import 'package:spendly_api/spendly_api.dart';

/// Falha de uma chamada à API, já traduzida para o que a interface precisa exibir.
sealed class ApiFailure implements Exception {
  const ApiFailure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkFailure extends ApiFailure {
  const NetworkFailure()
    : super(
        'Sem conexão com o servidor. Verifique sua internet e tente de novo.',
      );
}

class UnauthorizedFailure extends ApiFailure {
  const UnauthorizedFailure([
    super.message = 'Sua sessão expirou. Entre de novo.',
    this.code,
  ]);

  final ErrorCode? code;
}

class ForbiddenFailure extends ApiFailure {
  const ForbiddenFailure([
    super.message = 'Você não tem permissão para esta operação.',
  ]);
}

class ValidationFailure extends ApiFailure {
  const ValidationFailure(super.message, this.fieldErrors);

  /// Mensagens por campo; a chave nula guarda erros que não são de um campo só.
  final Map<String?, List<String>> fieldErrors;
}

/// Erro de negócio ou de requisição com o [code] estável do contrato.
class RequestFailure extends ApiFailure {
  const RequestFailure(super.message, this.code);

  final ErrorCode? code;
}

class ServerFailure extends ApiFailure {
  const ServerFailure()
    : super('Algo deu errado do nosso lado. Tente novamente mais tarde.');
}

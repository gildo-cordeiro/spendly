package app.spendly.api.error;

import java.net.URI;
import java.util.Arrays;
import java.util.Locale;
import org.springframework.http.HttpStatus;

/**
 * Códigos estáveis de erro do contrato. Os clientes decidem o comportamento pelo {@code code};
 * título e detalhe são textos em pt-BR para exibição e podem mudar.
 */
public enum ErrorCode {
  BAD_REQUEST(HttpStatus.BAD_REQUEST, "Requisição inválida", "A requisição não pôde ser interpretada."),
  VALIDATION_FAILED(HttpStatus.BAD_REQUEST, "Dados inválidos", "Um ou mais campos estão inválidos."),
  UNAUTHORIZED(HttpStatus.UNAUTHORIZED, "Não autenticado", "Faça login para continuar."),
  FORBIDDEN(HttpStatus.FORBIDDEN, "Acesso negado", "Você não tem permissão para esta operação."),
  NOT_FOUND(HttpStatus.NOT_FOUND, "Não encontrado", "O recurso solicitado não existe."),
  METHOD_NOT_ALLOWED(
      HttpStatus.METHOD_NOT_ALLOWED, "Método não permitido", "Este método HTTP não é aceito neste endereço."),
  NOT_ACCEPTABLE(
      HttpStatus.NOT_ACCEPTABLE, "Formato não suportado", "O formato de resposta pedido não é suportado."),
  CONFLICT(HttpStatus.CONFLICT, "Conflito", "A operação conflita com o estado atual do recurso."),
  PAYLOAD_TOO_LARGE(
      HttpStatus.CONTENT_TOO_LARGE, "Requisição muito grande", "O corpo da requisição excede o tamanho permitido."),
  UNSUPPORTED_MEDIA_TYPE(
      HttpStatus.UNSUPPORTED_MEDIA_TYPE, "Tipo de conteúdo não suportado", "Envie o corpo da requisição em JSON."),
  TOO_MANY_REQUESTS(
      HttpStatus.TOO_MANY_REQUESTS, "Muitas requisições", "Aguarde um pouco e tente novamente."),
  EMAIL_ALREADY_REGISTERED(
      HttpStatus.CONFLICT, "E-mail já cadastrado", "Já existe uma conta com este e-mail."),
  INVALID_VERIFICATION_TOKEN(
      HttpStatus.BAD_REQUEST,
      "Link de verificação inválido",
      "O link de verificação é inválido, expirou ou já foi usado. Peça um novo."),
  INVALID_CREDENTIALS(HttpStatus.UNAUTHORIZED, "Login inválido", "E-mail ou senha incorretos."),
  INVALID_REFRESH_TOKEN(
      HttpStatus.UNAUTHORIZED, "Sessão expirada", "Sua sessão expirou ou foi encerrada. Faça login novamente."),
  INTERNAL_ERROR(
      HttpStatus.INTERNAL_SERVER_ERROR, "Erro interno", "Ocorreu um erro inesperado. Tente novamente mais tarde.");

  private final HttpStatus status;
  private final String title;
  private final String defaultDetail;

  ErrorCode(HttpStatus status, String title, String defaultDetail) {
    this.status = status;
    this.title = title;
    this.defaultDetail = defaultDetail;
  }

  public HttpStatus status() {
    return status;
  }

  public String title() {
    return title;
  }

  public String defaultDetail() {
    return defaultDetail;
  }

  public URI type() {
    return URI.create("urn:spendly:problem:" + name().toLowerCase(Locale.ROOT).replace('_', '-'));
  }

  static ErrorCode forStatus(int status) {
    return Arrays.stream(values())
        .filter(code -> code != VALIDATION_FAILED && code.status.value() == status)
        .findFirst()
        .orElse(status >= 500 ? INTERNAL_ERROR : BAD_REQUEST);
  }
}

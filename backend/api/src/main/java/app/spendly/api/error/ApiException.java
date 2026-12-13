package app.spendly.api.error;

/** Erro de negócio ou de acesso que vira Problem Details com o código e o detalhe informados. */
public class ApiException extends RuntimeException {

  private final ErrorCode code;

  public ApiException(ErrorCode code, String detail) {
    super(detail);
    this.code = code;
  }

  public ApiException(ErrorCode code) {
    this(code, code.defaultDetail());
  }

  public ErrorCode code() {
    return code;
  }
}

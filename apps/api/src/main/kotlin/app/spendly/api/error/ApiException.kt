package app.spendly.api.error

/** Erro de negócio ou de acesso que vira Problem Details com o código e o detalhe informados. */
class ApiException(val code: ErrorCode, detail: String = code.defaultDetail) : RuntimeException(detail)

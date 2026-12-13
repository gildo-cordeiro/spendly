package app.spendly.api.error

class ApiException(val code: ErrorCode, detail: String = code.defaultDetail) : RuntimeException(detail)

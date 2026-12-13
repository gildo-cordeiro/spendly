package app.spendly.api.error

import org.slf4j.LoggerFactory
import org.springframework.beans.TypeMismatchException
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpStatusCode
import org.springframework.http.ProblemDetail
import org.springframework.http.ResponseEntity
import org.springframework.security.access.AccessDeniedException
import org.springframework.security.core.AuthenticationException
import org.springframework.web.bind.MethodArgumentNotValidException
import org.springframework.web.bind.MissingServletRequestParameterException
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.RestControllerAdvice
import org.springframework.web.context.request.WebRequest
import org.springframework.web.method.annotation.HandlerMethodValidationException
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException
import org.springframework.web.servlet.mvc.method.annotation.ResponseEntityExceptionHandler

private val log = LoggerFactory.getLogger(ApiExceptionHandler::class.java)

/** Converte toda falha da API em Problem Details (RFC 9457) com `code` estável e textos em pt-BR. */
@RestControllerAdvice
class ApiExceptionHandler : ResponseEntityExceptionHandler() {

    @ExceptionHandler(ApiException::class)
    fun handleApiException(ex: ApiException): ResponseEntity<ProblemDetail> =
        respond(problem(ex.code, ex.message ?: ex.code.defaultDetail))

    @ExceptionHandler(AuthenticationException::class)
    fun handleAuthentication(ex: AuthenticationException): ResponseEntity<ProblemDetail> =
        respond(problem(ErrorCode.UNAUTHORIZED))

    @ExceptionHandler(AccessDeniedException::class)
    fun handleAccessDenied(ex: AccessDeniedException): ResponseEntity<ProblemDetail> =
        respond(problem(ErrorCode.FORBIDDEN))

    @ExceptionHandler(Exception::class)
    fun handleUnexpected(ex: Exception): ResponseEntity<ProblemDetail> {
        log.error("Erro não tratado", ex)
        return respond(problem(ErrorCode.INTERNAL_ERROR))
    }

    override fun handleMethodArgumentNotValid(
        ex: MethodArgumentNotValidException,
        headers: HttpHeaders,
        status: HttpStatusCode,
        request: WebRequest,
    ): ResponseEntity<Any> {
        val violations = ex.fieldErrors.map { FieldViolation(it.field, it.defaultMessage) } +
            ex.globalErrors.map { FieldViolation(null, it.defaultMessage) }
        return validationFailed(violations, headers)
    }

    override fun handleHandlerMethodValidationException(
        ex: HandlerMethodValidationException,
        headers: HttpHeaders,
        status: HttpStatusCode,
        request: WebRequest,
    ): ResponseEntity<Any> {
        val violations = ex.parameterValidationResults.flatMap { result ->
            result.resolvableErrors.map { FieldViolation(result.methodParameter.parameterName, it.defaultMessage) }
        }
        return validationFailed(violations, headers)
    }

    override fun handleTypeMismatch(
        ex: TypeMismatchException,
        headers: HttpHeaders,
        status: HttpStatusCode,
        request: WebRequest,
    ): ResponseEntity<Any> {
        val field = if (ex is MethodArgumentTypeMismatchException) ex.name else ex.propertyName
        return validationFailed(listOf(FieldViolation(field, "valor em formato inválido")), headers)
    }

    override fun handleMissingServletRequestParameter(
        ex: MissingServletRequestParameterException,
        headers: HttpHeaders,
        status: HttpStatusCode,
        request: WebRequest,
    ): ResponseEntity<Any> = validationFailed(listOf(FieldViolation(ex.parameterName, "é obrigatório")), headers)

    override fun handleExceptionInternal(
        ex: Exception,
        body: Any?,
        headers: HttpHeaders,
        statusCode: HttpStatusCode,
        request: WebRequest,
    ): ResponseEntity<Any> {
        if (statusCode.is5xxServerError) {
            log.error("Erro interno do Spring MVC", ex)
        }
        val problem = problem(ErrorCode.forStatus(statusCode.value())).apply { status = statusCode.value() }
        return ResponseEntity.status(statusCode).headers(headers).body(problem)
    }

    private fun validationFailed(violations: List<FieldViolation>, headers: HttpHeaders): ResponseEntity<Any> {
        val problem = problem(ErrorCode.VALIDATION_FAILED).apply { setProperty("errors", violations) }
        return ResponseEntity.status(problem.status).headers(headers).body(problem)
    }

    private fun problem(code: ErrorCode, detail: String = code.defaultDetail): ProblemDetail =
        ProblemDetail.forStatusAndDetail(code.status, detail).apply {
            type = code.type
            title = code.title
            setProperty("code", code.name)
        }

    private fun respond(problem: ProblemDetail): ResponseEntity<ProblemDetail> =
        ResponseEntity.status(problem.status).body(problem)
}

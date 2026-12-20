package app.spendly.api.auth.web

import app.spendly.api.auth.service.AuthResult
import app.spendly.api.auth.service.AuthenticationService
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.Parameter
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.servlet.http.HttpServletResponse
import jakarta.validation.Valid
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.web.bind.annotation.CookieValue
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/auth/web")
@Tag(name = "auth-web")
internal class WebAuthController(
    private val authentication: AuthenticationService,
    private val cookie: WebRefreshCookie,
) {

    @PostMapping(path = ["/login"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "webLogin",
        summary = "Login da web: devolve o access token e grava o refresh token no cookie spendly_refresh",
        description = "E-mail ou senha errados respondem sempre INVALID_CREDENTIALS, sem dizer qual falhou. " +
            "Um cookie de sessão anterior neste navegador tem a sessão encerrada.",
    )
    fun login(
        @Valid @RequestBody request: LoginRequest,
        @Parameter(hidden = true) @CookieValue(WEB_REFRESH_COOKIE, required = false) previous: String?,
        response: HttpServletResponse,
    ): WebAuthResponse {
        val result = authentication.login(request.email!!, request.password!!, request.deviceName)
        if (!previous.isNullOrBlank()) {
            authentication.logout(previous)
        }
        return respond(result, response)
    }

    @PostMapping(path = ["/refresh"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "webRefresh",
        summary = "Troca o refresh token do cookie spendly_refresh por um access token novo e um cookie novo",
        description = "Cada refresh token vale uma vez. Reusar um já trocado encerra a sessão do dispositivo. " +
            "Sem cookie ou com cookie inválido responde INVALID_REFRESH_TOKEN e apaga o cookie.",
    )
    fun refresh(
        @Parameter(hidden = true) @CookieValue(WEB_REFRESH_COOKIE, required = false) token: String?,
        response: HttpServletResponse,
    ): WebAuthResponse {
        try {
            if (token.isNullOrBlank()) {
                throw ApiException(ErrorCode.INVALID_REFRESH_TOKEN)
            }
            return respond(authentication.refresh(token), response)
        } catch (ex: ApiException) {
            response.addHeader(HttpHeaders.SET_COOKIE, cookie.clear().toString())
            throw ex
        }
    }

    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "webLogout", summary = "Encerra a sessão do cookie spendly_refresh e apaga o cookie")
    fun logout(
        @Parameter(hidden = true) @CookieValue(WEB_REFRESH_COOKIE, required = false) token: String?,
        response: HttpServletResponse,
    ) {
        if (!token.isNullOrBlank()) {
            authentication.logout(token)
        }
        response.addHeader(HttpHeaders.SET_COOKIE, cookie.clear().toString())
    }

    private fun respond(result: AuthResult, response: HttpServletResponse): WebAuthResponse {
        response.addHeader(
            HttpHeaders.SET_COOKIE,
            cookie.issue(result.refreshToken, result.refreshTokenExpiresAt).toString(),
        )
        return WebAuthResponse.from(result)
    }
}

package app.spendly.api.auth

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
        summary = "Login da web: devolve o access token e grava o refresh token em cookie HttpOnly",
        description = "E-mail ou senha errados respondem sempre INVALID_CREDENTIALS, sem dizer qual falhou.",
    )
    fun login(@Valid @RequestBody request: LoginRequest, response: HttpServletResponse): WebAuthResponse =
        respond(authentication.login(request.email!!, request.password!!, request.deviceName), response)

    @PostMapping(path = ["/refresh"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "webRefresh",
        summary = "Troca o refresh token do cookie por um access token novo e um cookie novo",
        description = "Cada refresh token vale uma vez. Reusar um já trocado encerra a sessão do dispositivo.",
    )
    fun refresh(
        @Parameter(hidden = true) @CookieValue(WEB_REFRESH_COOKIE, required = false) token: String?,
        response: HttpServletResponse,
    ): WebAuthResponse {
        if (token.isNullOrBlank()) {
            throw ApiException(ErrorCode.INVALID_REFRESH_TOKEN)
        }
        return respond(authentication.refresh(token), response)
    }

    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "webLogout", summary = "Encerra a sessão da web e apaga o cookie do refresh token")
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

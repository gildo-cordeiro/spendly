package app.spendly.api.auth.web

import app.spendly.api.auth.service.AuthenticationService
import app.spendly.api.auth.service.EmailVerificationService
import app.spendly.api.auth.service.PasswordResetService
import app.spendly.api.auth.service.RegistrationService
import app.spendly.api.auth.token.SESSION_CLAIM
import app.spendly.api.user.web.UserResponse
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.util.UUID
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/auth")
@Tag(name = "auth")
internal class AuthController(
    private val registration: RegistrationService,
    private val emailVerification: EmailVerificationService,
    private val authentication: AuthenticationService,
    private val passwordReset: PasswordResetService,
) {

    @PostMapping(path = ["/register"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(operationId = "register", summary = "Cria a conta e envia o e-mail de verificação")
    fun register(@Valid @RequestBody request: RegisterRequest): UserResponse =
        UserResponse.from(registration.register(request.name!!, request.email!!, request.password!!))

    @PostMapping("/email-verification/confirm")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "confirmEmail", summary = "Confirma o e-mail com o token recebido")
    fun confirmEmail(@Valid @RequestBody request: ConfirmEmailRequest) {
        emailVerification.confirm(request.token!!)
    }

    @PostMapping("/email-verification/resend")
    @ResponseStatus(HttpStatus.ACCEPTED)
    @Operation(
        operationId = "resendVerificationEmail",
        summary = "Reenvia o e-mail de verificação",
        description = "Responde 202 exista ou não a conta, para não revelar quem está cadastrado.",
    )
    fun resendVerificationEmail(@Valid @RequestBody request: ResendVerificationRequest) {
        emailVerification.resend(request.email!!)
    }

    @PostMapping("/password-reset/request")
    @ResponseStatus(HttpStatus.ACCEPTED)
    @Operation(
        operationId = "requestPasswordReset",
        summary = "Envia por e-mail o link para criar uma nova senha",
        description = "Responde 202 exista ou não a conta, para não revelar quem está cadastrado.",
    )
    fun requestPasswordReset(@Valid @RequestBody request: PasswordResetRequest) {
        passwordReset.request(request.email!!)
    }

    @PostMapping("/password-reset/confirm")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "confirmPasswordReset",
        summary = "Troca a senha com o token recebido por e-mail",
        description = "O token vale uma vez. A troca encerra todas as sessões do usuário.",
    )
    fun confirmPasswordReset(@Valid @RequestBody request: ConfirmPasswordResetRequest) {
        passwordReset.confirm(request.token!!, request.newPassword!!)
    }

    @PostMapping(path = ["/login"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "login",
        summary = "Entra com e-mail e senha e abre uma sessão para o dispositivo",
        description = "E-mail ou senha errados respondem sempre INVALID_CREDENTIALS, sem dizer qual falhou.",
    )
    fun login(@Valid @RequestBody request: LoginRequest): AuthTokensResponse =
        AuthTokensResponse.from(authentication.login(request.email!!, request.password!!, request.deviceName))

    @PostMapping(path = ["/refresh"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "refreshTokens",
        summary = "Troca o refresh token por um par novo",
        description = "Cada refresh token vale uma vez. Reusar um já trocado encerra a sessão do dispositivo.",
    )
    fun refresh(@Valid @RequestBody request: RefreshTokenRequest): AuthTokensResponse =
        AuthTokensResponse.from(authentication.refresh(request.refreshToken!!))

    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "logout", summary = "Encerra a sessão do dispositivo dono do refresh token")
    fun logout(@Valid @RequestBody request: RefreshTokenRequest) {
        authentication.logout(request.refreshToken!!)
    }

    @GetMapping(path = ["/sessions"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @SecurityRequirement(name = "bearerAuth")
    @Operation(operationId = "listSessions", summary = "Lista as sessões ativas do usuário")
    fun sessions(@AuthenticationPrincipal jwt: Jwt): List<SessionResponse> =
        authentication.activeSessions(jwt.userId, jwt.sessionId).map(SessionResponse::from)

    @DeleteMapping("/sessions/{sessionId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @SecurityRequirement(name = "bearerAuth")
    @Operation(
        operationId = "revokeSession",
        summary = "Encerra uma sessão do usuário",
        description = "O access token da sessão encerrada continua válido até vencer (no máximo 15 minutos).",
    )
    fun revokeSession(@AuthenticationPrincipal jwt: Jwt, @PathVariable sessionId: UUID) {
        authentication.revokeSession(jwt.userId, sessionId)
    }

    private val Jwt.userId: UUID
        get() = UUID.fromString(subject)

    private val Jwt.sessionId: UUID?
        get() = getClaimAsString(SESSION_CLAIM)?.let(UUID::fromString)
}

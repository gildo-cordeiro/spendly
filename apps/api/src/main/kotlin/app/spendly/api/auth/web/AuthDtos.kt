package app.spendly.api.auth.web

import app.spendly.api.auth.service.AuthResult
import app.spendly.api.auth.service.SessionView
import app.spendly.api.user.web.UserResponse
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.Email
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Size
import java.time.Instant
import java.util.UUID

data class RegisterRequest(
    @field:NotBlank @field:Size(max = 100) val name: String?,
    @field:NotBlank @field:Email @field:Size(max = 254) val email: String?,
    @field:NotNull @field:Password @field:Schema(format = "password", minLength = 8, maxLength = 72)
    val password: String?,
) {
    override fun toString() = "RegisterRequest[email=$email]"
}

data class ConfirmEmailRequest(@field:NotBlank @field:Size(max = 100) val token: String?) {
    override fun toString() = "ConfirmEmailRequest[]"
}

data class ResendVerificationRequest(@field:NotBlank @field:Email @field:Size(max = 254) val email: String?)

data class PasswordResetRequest(@field:NotBlank @field:Email @field:Size(max = 254) val email: String?)

data class ConfirmPasswordResetRequest(
    @field:NotBlank @field:Size(max = 100) val token: String?,
    @field:NotNull @field:Password @field:Schema(format = "password", minLength = 8, maxLength = 72)
    val newPassword: String?,
) {
    override fun toString() = "ConfirmPasswordResetRequest[]"
}

data class LoginRequest(
    @field:NotBlank @field:Size(max = 254) val email: String?,
    @field:NotBlank @field:Size(max = 200) @field:Schema(format = "password") val password: String?,
    @field:Size(max = 100) @field:Schema(description = "Nome do dispositivo, exibido na lista de sessões")
    val deviceName: String? = null,
) {
    override fun toString() = "LoginRequest[email=$email]"
}

data class RefreshTokenRequest(@field:NotBlank @field:Size(max = 100) val refreshToken: String?) {
    override fun toString() = "RefreshTokenRequest[]"
}

@Schema(name = "AuthTokens")
data class AuthTokensResponse(
    val accessToken: String,
    val accessTokenExpiresAt: Instant,
    val refreshToken: String,
    val refreshTokenExpiresAt: Instant,
    @field:Schema(allowableValues = ["Bearer"]) val tokenType: String,
    val user: UserResponse,
) {
    override fun toString() = "AuthTokensResponse[user=${user.id}]"

    companion object {
        fun from(result: AuthResult) = AuthTokensResponse(
            result.accessToken,
            result.accessTokenExpiresAt,
            result.refreshToken,
            result.refreshTokenExpiresAt,
            "Bearer",
            UserResponse.from(result.user),
        )
    }
}

@Schema(name = "Session")
data class SessionResponse(
    val id: UUID,
    val deviceName: String?,
    val createdAt: Instant,
    val lastUsedAt: Instant,
    @field:Schema(description = "Sessão do token usado nesta requisição") val current: Boolean,
) {
    companion object {
        fun from(view: SessionView) =
            SessionResponse(view.id, view.deviceName, view.createdAt, view.lastUsedAt, view.current)
    }
}

@Schema(name = "WebAuthTokens")
data class WebAuthResponse(
    val accessToken: String,
    val accessTokenExpiresAt: Instant,
    @field:Schema(allowableValues = ["Bearer"]) val tokenType: String,
    val user: UserResponse,
) {
    override fun toString() = "WebAuthResponse[user=${user.id}]"

    companion object {
        fun from(result: AuthResult) =
            WebAuthResponse(result.accessToken, result.accessTokenExpiresAt, "Bearer", UserResponse.from(result.user))
    }
}

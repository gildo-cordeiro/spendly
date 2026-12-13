package app.spendly.api.auth;

import app.spendly.api.auth.AuthenticationService.AuthResult;
import app.spendly.api.auth.AuthenticationService.SessionView;
import app.spendly.api.user.UserResponse;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Instant;
import java.util.UUID;

final class AuthDtos {

  private AuthDtos() {}

  record RegisterRequest(
      @NotBlank @Size(max = 100) String name,
      @NotBlank @Email @Size(max = 254) String email,
      @NotNull @Password @Schema(format = "password", minLength = 8, maxLength = 72) String password) {

    @Override
    public String toString() {
      return "RegisterRequest[email=" + email + "]";
    }
  }

  record ConfirmEmailRequest(@NotBlank @Size(max = 100) String token) {

    @Override
    public String toString() {
      return "ConfirmEmailRequest[]";
    }
  }

  record ResendVerificationRequest(@NotBlank @Email @Size(max = 254) String email) {}

  record LoginRequest(
      @NotBlank @Size(max = 254) String email,
      @NotBlank @Size(max = 200) @Schema(format = "password") String password,
      @Size(max = 100) @Schema(description = "Nome do dispositivo, exibido na lista de sessões") String deviceName) {

    @Override
    public String toString() {
      return "LoginRequest[email=" + email + "]";
    }
  }

  record RefreshTokenRequest(@NotBlank @Size(max = 100) String refreshToken) {

    @Override
    public String toString() {
      return "RefreshTokenRequest[]";
    }
  }

  @Schema(name = "AuthTokens")
  record AuthTokensResponse(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String accessToken,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) Instant accessTokenExpiresAt,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String refreshToken,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) Instant refreshTokenExpiresAt,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED, allowableValues = "Bearer") String tokenType,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) UserResponse user) {

    static AuthTokensResponse from(AuthResult result) {
      return new AuthTokensResponse(
          result.accessToken(),
          result.accessTokenExpiresAt(),
          result.refreshToken(),
          result.refreshTokenExpiresAt(),
          "Bearer",
          UserResponse.from(result.user()));
    }

    @Override
    public String toString() {
      return "AuthTokensResponse[user=" + user.id() + "]";
    }
  }

  @Schema(name = "Session")
  record SessionResponse(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) UUID id,
      String deviceName,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) Instant createdAt,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) Instant lastUsedAt,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED, description = "Sessão do token usado nesta requisição")
          boolean current) {

    static SessionResponse from(SessionView view) {
      return new SessionResponse(view.id(), view.deviceName(), view.createdAt(), view.lastUsedAt(), view.current());
    }
  }
}

package app.spendly.api.auth;

import app.spendly.api.user.User;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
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

  @Schema(name = "User")
  record UserResponse(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) UUID id,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String name,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String email,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) boolean emailVerified) {

    static UserResponse from(User user) {
      return new UserResponse(user.getId(), user.getName(), user.getEmail(), user.isEmailVerified());
    }
  }
}

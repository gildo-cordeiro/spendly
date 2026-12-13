package app.spendly.api.auth;

import app.spendly.api.auth.AuthDtos.ConfirmEmailRequest;
import app.spendly.api.auth.AuthDtos.RegisterRequest;
import app.spendly.api.auth.AuthDtos.ResendVerificationRequest;
import app.spendly.api.auth.AuthDtos.UserResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/auth")
@Tag(name = "auth")
class AuthController {

  private final RegistrationService registration;
  private final EmailVerificationService emailVerification;

  AuthController(RegistrationService registration, EmailVerificationService emailVerification) {
    this.registration = registration;
    this.emailVerification = emailVerification;
  }

  @PostMapping(path = "/register", produces = MediaType.APPLICATION_JSON_VALUE)
  @ResponseStatus(HttpStatus.CREATED)
  @Operation(operationId = "register", summary = "Cria a conta e envia o e-mail de verificação")
  UserResponse register(@Valid @RequestBody RegisterRequest request) {
    return UserResponse.from(registration.register(request.name(), request.email(), request.password()));
  }

  @PostMapping("/email-verification/confirm")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  @Operation(operationId = "confirmEmail", summary = "Confirma o e-mail com o token recebido")
  void confirmEmail(@Valid @RequestBody ConfirmEmailRequest request) {
    emailVerification.confirm(request.token());
  }

  @PostMapping("/email-verification/resend")
  @ResponseStatus(HttpStatus.ACCEPTED)
  @Operation(
      operationId = "resendVerificationEmail",
      summary = "Reenvia o e-mail de verificação",
      description = "Responde 202 exista ou não a conta, para não revelar quem está cadastrado.")
  void resendVerificationEmail(@Valid @RequestBody ResendVerificationRequest request) {
    emailVerification.resend(request.email());
  }
}

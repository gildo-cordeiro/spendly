package app.spendly.api.auth;

import app.spendly.api.auth.AuthDtos.AuthTokensResponse;
import app.spendly.api.auth.AuthDtos.ConfirmEmailRequest;
import app.spendly.api.auth.AuthDtos.LoginRequest;
import app.spendly.api.auth.AuthDtos.RefreshTokenRequest;
import app.spendly.api.auth.AuthDtos.RegisterRequest;
import app.spendly.api.auth.AuthDtos.ResendVerificationRequest;
import app.spendly.api.auth.AuthDtos.SessionResponse;
import app.spendly.api.user.UserResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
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
  private final AuthenticationService authentication;

  AuthController(
      RegistrationService registration,
      EmailVerificationService emailVerification,
      AuthenticationService authentication) {
    this.registration = registration;
    this.emailVerification = emailVerification;
    this.authentication = authentication;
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

  @PostMapping(path = "/login", produces = MediaType.APPLICATION_JSON_VALUE)
  @Operation(
      operationId = "login",
      summary = "Entra com e-mail e senha e abre uma sessão para o dispositivo",
      description = "E-mail ou senha errados respondem sempre INVALID_CREDENTIALS, sem dizer qual falhou.")
  AuthTokensResponse login(@Valid @RequestBody LoginRequest request) {
    return AuthTokensResponse.from(authentication.login(request.email(), request.password(), request.deviceName()));
  }

  @PostMapping(path = "/refresh", produces = MediaType.APPLICATION_JSON_VALUE)
  @Operation(
      operationId = "refreshTokens",
      summary = "Troca o refresh token por um par novo",
      description = "Cada refresh token vale uma vez. Reusar um já trocado encerra a sessão do dispositivo.")
  AuthTokensResponse refresh(@Valid @RequestBody RefreshTokenRequest request) {
    return AuthTokensResponse.from(authentication.refresh(request.refreshToken()));
  }

  @PostMapping("/logout")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  @Operation(operationId = "logout", summary = "Encerra a sessão do dispositivo dono do refresh token")
  void logout(@Valid @RequestBody RefreshTokenRequest request) {
    authentication.logout(request.refreshToken());
  }

  @GetMapping(path = "/sessions", produces = MediaType.APPLICATION_JSON_VALUE)
  @SecurityRequirement(name = "bearerAuth")
  @Operation(operationId = "listSessions", summary = "Lista as sessões ativas do usuário")
  List<SessionResponse> sessions(@AuthenticationPrincipal Jwt jwt) {
    return authentication.activeSessions(userId(jwt), sessionId(jwt)).stream().map(SessionResponse::from).toList();
  }

  @DeleteMapping("/sessions/{sessionId}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  @SecurityRequirement(name = "bearerAuth")
  @Operation(
      operationId = "revokeSession",
      summary = "Encerra uma sessão do usuário",
      description = "O access token da sessão encerrada continua válido até vencer (no máximo 15 minutos).")
  void revokeSession(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID sessionId) {
    authentication.revokeSession(userId(jwt), sessionId);
  }

  private static UUID userId(Jwt jwt) {
    return UUID.fromString(jwt.getSubject());
  }

  private static UUID sessionId(Jwt jwt) {
    String sid = jwt.getClaimAsString(AccessTokenIssuer.SESSION_CLAIM);
    return sid == null ? null : UUID.fromString(sid);
  }
}

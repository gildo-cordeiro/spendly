package app.spendly.api.user;

import app.spendly.api.error.ApiException;
import app.spendly.api.error.ErrorCode;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.UUID;
import org.springframework.http.MediaType;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/account")
@Tag(name = "account")
@SecurityRequirement(name = "bearerAuth")
class AccountController {

  private final UserRepository users;

  AccountController(UserRepository users) {
    this.users = users;
  }

  @GetMapping(produces = MediaType.APPLICATION_JSON_VALUE)
  @Transactional(readOnly = true)
  @Operation(operationId = "getAccount", summary = "Devolve o usuário logado")
  UserResponse account(@AuthenticationPrincipal Jwt jwt) {
    return users.findById(UUID.fromString(jwt.getSubject()))
        .map(UserResponse::from)
        .orElseThrow(() -> new ApiException(ErrorCode.UNAUTHORIZED));
  }
}

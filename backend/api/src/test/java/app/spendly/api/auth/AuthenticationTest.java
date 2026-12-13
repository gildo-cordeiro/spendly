package app.spendly.api.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import app.spendly.api.TestcontainersConfig;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import({TestcontainersConfig.class, AuthenticationTest.WhoAmIController.class})
class AuthenticationTest {

  private static final String PASSWORD = "senha-forte-123";

  @RestController
  static class WhoAmIController {

    @GetMapping("/test-whoami")
    String whoAmI(@AuthenticationPrincipal Jwt jwt) {
      return jwt.getSubject();
    }
  }

  @Autowired MockMvc mvc;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtEncoder jwtEncoder;
  @Autowired ObjectMapper json;

  @BeforeEach
  void clean() throws Exception {
    jdbc.update("delete from refresh_tokens");
    jdbc.update("delete from auth_sessions");
    jdbc.update("delete from email_verification_tokens");
    jdbc.update("delete from users");
    mvc.perform(post("/v1/auth/register")
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"name\": \"Gildo\", \"email\": \"gildo@example.com\", \"password\": \"%s\"}".formatted(PASSWORD)))
        .andExpect(status().isCreated());
  }

  @Test
  void loginReturnsShortLivedJwtAndOpaqueRefreshToken() throws Exception {
    JsonNode tokens = body(login("Gildo@Example.com", PASSWORD, "Pixel 8")
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.tokenType").value("Bearer"))
        .andExpect(jsonPath("$.user.email").value("gildo@example.com"))
        .andExpect(jsonPath("$.user.emailVerified").value(false)));

    Instant accessExpiresAt = Instant.parse(tokens.get("accessTokenExpiresAt").asString());
    assertThat(accessExpiresAt).isBetween(Instant.now().plusSeconds(14 * 60), Instant.now().plusSeconds(15 * 60 + 5));
    assertThat(tokens.get("accessToken").asString().split("\\.")).hasSize(3);

    String refresh = tokens.get("refreshToken").asString();
    assertThat(refresh.split("\\.")).hasSize(1);
    assertThat(jdbc.queryForList("select token_hash from refresh_tokens", String.class))
        .containsExactly(OpaqueTokens.hash(refresh));
    assertThat(jdbc.queryForObject("select device_name from auth_sessions", String.class)).isEqualTo("Pixel 8");
  }

  @Test
  void wrongPasswordAndUnknownEmailGetTheSameError() throws Exception {
    login("gildo@example.com", "senha-errada-000", null)
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("INVALID_CREDENTIALS"));
    login("ninguem@example.com", PASSWORD, null)
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("INVALID_CREDENTIALS"));
    login("gildo@example.com", "ç".repeat(40), null)
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("INVALID_CREDENTIALS"));
  }

  @Test
  void refreshRotatesTokens() throws Exception {
    JsonNode first = body(login("gildo@example.com", PASSWORD, null));

    JsonNode second = body(refresh(first.get("refreshToken").asString()).andExpect(status().isOk()));

    assertThat(second.get("refreshToken").asString()).isNotEqualTo(first.get("refreshToken").asString());
    refresh(second.get("refreshToken").asString()).andExpect(status().isOk());
  }

  @Test
  void reusingRotatedRefreshTokenRevokesTheWholeSession() throws Exception {
    JsonNode first = body(login("gildo@example.com", PASSWORD, null));
    JsonNode second = body(refresh(first.get("refreshToken").asString()));

    refresh(first.get("refreshToken").asString())
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("INVALID_REFRESH_TOKEN"));

    refresh(second.get("refreshToken").asString())
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("INVALID_REFRESH_TOKEN"));
    assertThat(jdbc.queryForObject("select revoked_at is not null from auth_sessions", Boolean.class)).isTrue();
  }

  @Test
  void reuseRevokesOnlyThatDevice() throws Exception {
    JsonNode phone = body(login("gildo@example.com", PASSWORD, "Celular"));
    JsonNode laptop = body(login("gildo@example.com", PASSWORD, "Notebook"));
    refresh(phone.get("refreshToken").asString());

    refresh(phone.get("refreshToken").asString()).andExpect(status().isUnauthorized());

    refresh(laptop.get("refreshToken").asString()).andExpect(status().isOk());
  }

  @Test
  void publicRoutesIgnoreAnExpiredAccessToken() throws Exception {
    JsonNode tokens = body(login("gildo@example.com", PASSWORD, null));
    String expired = jwt(UUID.randomUUID(), Instant.now().minusSeconds(3600), Instant.now().minusSeconds(1800), "spendly-api");

    mvc.perform(post("/v1/auth/refresh")
            .header("Authorization", "Bearer " + expired)
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"refreshToken\": \"%s\"}".formatted(tokens.get("refreshToken").asString())))
        .andExpect(status().isOk());
    mvc.perform(get("/health").header("Authorization", "Bearer " + expired)).andExpect(status().isOk());
  }

  @Test
  void expiredOrUnknownRefreshTokenIsRejected() throws Exception {
    JsonNode tokens = body(login("gildo@example.com", PASSWORD, null));
    jdbc.update("update refresh_tokens set expires_at = now() - interval '1 minute'");

    refresh(tokens.get("refreshToken").asString()).andExpect(status().isUnauthorized());
    refresh("nao-existe").andExpect(status().isUnauthorized());
  }

  @Test
  void logoutRevokesTheDeviceSession() throws Exception {
    JsonNode tokens = body(login("gildo@example.com", PASSWORD, null));

    logout(tokens.get("refreshToken").asString()).andExpect(status().isNoContent());

    refresh(tokens.get("refreshToken").asString()).andExpect(status().isUnauthorized());
    logout("nao-existe").andExpect(status().isNoContent());
  }

  @Test
  void listsAndRevokesOwnSessions() throws Exception {
    JsonNode phone = body(login("gildo@example.com", PASSWORD, "Celular"));
    JsonNode laptop = body(login("gildo@example.com", PASSWORD, "Notebook"));
    String phoneAccess = phone.get("accessToken").asString();

    JsonNode sessions = body(mvc.perform(get("/v1/auth/sessions").header("Authorization", "Bearer " + phoneAccess))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.length()").value(2)));
    String laptopSessionId = null;
    for (JsonNode session : sessions) {
      if (session.get("deviceName").asString().equals("Notebook")) {
        laptopSessionId = session.get("id").asString();
        assertThat(session.get("current").asBoolean()).isFalse();
      } else {
        assertThat(session.get("current").asBoolean()).isTrue();
      }
    }

    mvc.perform(delete("/v1/auth/sessions/" + laptopSessionId).header("Authorization", "Bearer " + phoneAccess))
        .andExpect(status().isNoContent());

    refresh(laptop.get("refreshToken").asString()).andExpect(status().isUnauthorized());
    mvc.perform(get("/v1/auth/sessions").header("Authorization", "Bearer " + phoneAccess))
        .andExpect(jsonPath("$.length()").value(1));
  }

  @Test
  void cannotRevokeAnotherUsersSession() throws Exception {
    JsonNode gildo = body(login("gildo@example.com", PASSWORD, null));
    mvc.perform(post("/v1/auth/register")
        .contentType(MediaType.APPLICATION_JSON)
        .content("{\"name\": \"Outra\", \"email\": \"outra@example.com\", \"password\": \"%s\"}".formatted(PASSWORD)));
    JsonNode other = body(login("outra@example.com", PASSWORD, null));
    String otherSessionId = jdbc.queryForObject(
        "select s.id::text from auth_sessions s join users u on u.id = s.user_id where u.email = 'outra@example.com'",
        String.class);

    mvc.perform(delete("/v1/auth/sessions/" + otherSessionId)
            .header("Authorization", "Bearer " + gildo.get("accessToken").asString()))
        .andExpect(status().isNotFound());
    refresh(other.get("refreshToken").asString()).andExpect(status().isOk());
  }

  @Test
  void accountReturnsTheLoggedUser() throws Exception {
    JsonNode tokens = body(login("gildo@example.com", PASSWORD, null));

    mvc.perform(get("/v1/account").header("Authorization", "Bearer " + tokens.get("accessToken").asString()))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.email").value("gildo@example.com"));
    mvc.perform(get("/v1/account")).andExpect(status().isUnauthorized()).andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
  }

  @Test
  void protectedEndpointsValidateJwtWithoutTheDatabase() throws Exception {
    UUID userNotInDatabase = UUID.randomUUID();
    String token = jwt(userNotInDatabase, Instant.now(), Instant.now().plusSeconds(60), "spendly-api");

    mvc.perform(get("/v1/test-whoami").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(result -> assertThat(result.getResponse().getContentAsString()).isEqualTo(userNotInDatabase.toString()));
  }

  @Test
  void rejectsExpiredTamperedOrForeignIssuerJwt() throws Exception {
    UUID user = UUID.randomUUID();
    String expired = jwt(user, Instant.now().minusSeconds(3600), Instant.now().minusSeconds(1800), "spendly-api");
    String foreign = jwt(user, Instant.now(), Instant.now().plusSeconds(60), "outro-emissor");
    String valid = jwt(user, Instant.now(), Instant.now().plusSeconds(60), "spendly-api");
    String tampered = valid.substring(0, valid.lastIndexOf('.') + 1) + "assinatura-invalida";

    for (String token : new String[] {expired, foreign, tampered, "nao-e-jwt"}) {
      mvc.perform(get("/v1/test-whoami").header("Authorization", "Bearer " + token))
          .andExpect(status().isUnauthorized())
          .andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
    }
  }

  private String jwt(UUID subject, Instant issuedAt, Instant expiresAt, String issuer) {
    JwtClaimsSet claims = JwtClaimsSet.builder()
        .issuer(issuer)
        .subject(subject.toString())
        .issuedAt(issuedAt)
        .expiresAt(expiresAt)
        .build();
    return jwtEncoder.encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims))
        .getTokenValue();
  }

  private ResultActions login(String email, String password, String deviceName) throws Exception {
    String device = deviceName == null ? "" : ", \"deviceName\": \"%s\"".formatted(deviceName);
    return mvc.perform(post("/v1/auth/login")
        .contentType(MediaType.APPLICATION_JSON)
        .content("{\"email\": \"%s\", \"password\": \"%s\"%s}".formatted(email, password, device)));
  }

  private ResultActions refresh(String token) throws Exception {
    return mvc.perform(post("/v1/auth/refresh")
        .contentType(MediaType.APPLICATION_JSON)
        .content("{\"refreshToken\": \"%s\"}".formatted(token)));
  }

  private ResultActions logout(String token) throws Exception {
    return mvc.perform(post("/v1/auth/logout")
        .contentType(MediaType.APPLICATION_JSON)
        .content("{\"refreshToken\": \"%s\"}".formatted(token)));
  }

  private JsonNode body(ResultActions result) throws Exception {
    return json.readTree(result.andReturn().getResponse().getContentAsString());
  }
}

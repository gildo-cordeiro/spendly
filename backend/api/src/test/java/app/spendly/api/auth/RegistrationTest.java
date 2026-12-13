package app.spendly.api.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import app.spendly.api.TestcontainersConfig;
import app.spendly.api.email.EmailMessage;
import app.spendly.api.email.EmailSender;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import({TestcontainersConfig.class, RegistrationTest.CapturingEmailConfig.class})
class RegistrationTest {

  private static final Pattern TOKEN_IN_LINK = Pattern.compile("token=([A-Za-z0-9_-]+)");

  @TestConfiguration(proxyBeanMethods = false)
  static class CapturingEmailConfig {

    @Bean
    @Primary
    CapturingEmailSender capturingEmailSender() {
      return new CapturingEmailSender();
    }
  }

  static class CapturingEmailSender implements EmailSender {

    final List<EmailMessage> sent = new ArrayList<>();

    @Override
    public synchronized void send(EmailMessage message) {
      sent.add(message);
    }
  }

  @Autowired MockMvc mvc;
  @Autowired JdbcTemplate jdbc;
  @Autowired PasswordEncoder passwordEncoder;
  @Autowired CapturingEmailSender emails;

  @BeforeEach
  void clean() {
    jdbc.update("delete from email_verification_tokens");
    jdbc.update("delete from users");
    emails.sent.clear();
  }

  @Test
  void registersUserWithBcryptHashAndSendsVerificationEmail() throws Exception {
    register("  Gildo  ", "Gildo@Example.com", "senha-forte-123")
        .andExpect(status().isCreated())
        .andExpect(jsonPath("$.id").isNotEmpty())
        .andExpect(jsonPath("$.name").value("Gildo"))
        .andExpect(jsonPath("$.email").value("gildo@example.com"))
        .andExpect(jsonPath("$.emailVerified").value(false))
        .andExpect(jsonPath("$.password").doesNotExist());

    String hash = jdbc.queryForObject(
        "select password_hash from users where email = 'gildo@example.com'", String.class);
    assertThat(hash).startsWith("$2").doesNotContain("senha-forte-123");
    assertThat(passwordEncoder.matches("senha-forte-123", hash)).isTrue();

    assertThat(emails.sent).singleElement().satisfies(email -> {
      assertThat(email.to()).isEqualTo("gildo@example.com");
      assertThat(email.textBody()).contains("verificar-email?token=");
    });
  }

  @Test
  void storesOnlyTheHashOfTheVerificationToken() throws Exception {
    register("Gildo", "gildo@example.com", "senha-forte-123").andExpect(status().isCreated());
    String token = lastToken();

    List<String> stored = jdbc.queryForList("select token_hash from email_verification_tokens", String.class);
    assertThat(stored).containsExactly(OpaqueTokens.hash(token)).doesNotContain(token);
  }

  @Test
  void rejectsDuplicateEmailIgnoringCase() throws Exception {
    register("Gildo", "gildo@example.com", "senha-forte-123").andExpect(status().isCreated());

    register("Outro", "GILDO@example.com", "outra-senha-456")
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("EMAIL_ALREADY_REGISTERED"));
    assertThat(jdbc.queryForObject("select count(*) from users", Integer.class)).isEqualTo(1);
  }

  @Test
  void validatesNameEmailAndPassword() throws Exception {
    register("", "nao-e-email", "curta")
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
        .andExpect(jsonPath("$.errors[*].field").value(hasItem("name")))
        .andExpect(jsonPath("$.errors[*].field").value(hasItem("email")))
        .andExpect(jsonPath("$.errors[*].field").value(hasItem("password")));
  }

  @Test
  void rejectsPasswordLongerThanBcryptLimitInBytes() throws Exception {
    register("Gildo", "gildo@example.com", "ç".repeat(37))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.errors[0].field").value("password"));

    register("Gildo", "gildo@example.com", "ç".repeat(36)).andExpect(status().isCreated());
  }

  @Test
  void confirmsEmailOnceWithValidToken() throws Exception {
    register("Gildo", "gildo@example.com", "senha-forte-123").andExpect(status().isCreated());
    String token = lastToken();

    confirm(token).andExpect(status().isNoContent());
    assertThat(isVerified("gildo@example.com")).isTrue();

    confirm(token)
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("INVALID_VERIFICATION_TOKEN"));
  }

  @Test
  void rejectsUnknownToken() throws Exception {
    confirm("token-que-nao-existe")
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("INVALID_VERIFICATION_TOKEN"));
  }

  @Test
  void rejectsExpiredToken() throws Exception {
    register("Gildo", "gildo@example.com", "senha-forte-123").andExpect(status().isCreated());
    String token = lastToken();
    jdbc.update("update email_verification_tokens set expires_at = now() - interval '1 minute'");

    confirm(token)
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("INVALID_VERIFICATION_TOKEN"));
    assertThat(isVerified("gildo@example.com")).isFalse();
  }

  @Test
  void resendIssuesNewTokenAndInvalidatesPreviousOne() throws Exception {
    register("Gildo", "gildo@example.com", "senha-forte-123").andExpect(status().isCreated());
    String first = lastToken();
    jdbc.update("update email_verification_tokens set created_at = now() - interval '2 minutes'");

    resend("GILDO@example.com").andExpect(status().isAccepted());
    String second = lastToken();

    assertThat(second).isNotEqualTo(first);
    confirm(first).andExpect(status().isBadRequest());
    confirm(second).andExpect(status().isNoContent());
  }

  @Test
  void resendRespectsCooldown() throws Exception {
    register("Gildo", "gildo@example.com", "senha-forte-123").andExpect(status().isCreated());

    resend("gildo@example.com").andExpect(status().isAccepted());

    assertThat(emails.sent).hasSize(1);
  }

  @Test
  void resendAnswersTheSameForUnknownOrVerifiedEmail() throws Exception {
    resend("ninguem@example.com").andExpect(status().isAccepted());

    register("Gildo", "gildo@example.com", "senha-forte-123").andExpect(status().isCreated());
    confirm(lastToken()).andExpect(status().isNoContent());
    jdbc.update("update email_verification_tokens set created_at = now() - interval '2 minutes'");
    resend("gildo@example.com").andExpect(status().isAccepted());

    assertThat(emails.sent).hasSize(1);
  }

  @Test
  void otherEndpointsStillRequireAuthentication() throws Exception {
    mvc.perform(post("/v1/auth/qualquer").contentType(MediaType.APPLICATION_JSON).content("{}"))
        .andExpect(status().isUnauthorized());
  }

  private ResultActions register(String name, String email, String password) throws Exception {
    return mvc.perform(post("/v1/auth/register")
        .contentType(MediaType.APPLICATION_JSON)
        .content("""
            {"name": "%s", "email": "%s", "password": "%s"}
            """.formatted(name, email, password)));
  }

  private ResultActions confirm(String token) throws Exception {
    return mvc.perform(post("/v1/auth/email-verification/confirm")
        .contentType(MediaType.APPLICATION_JSON)
        .content("{\"token\": \"%s\"}".formatted(token)));
  }

  private ResultActions resend(String email) throws Exception {
    return mvc.perform(post("/v1/auth/email-verification/resend")
        .contentType(MediaType.APPLICATION_JSON)
        .content("{\"email\": \"%s\"}".formatted(email)));
  }

  private String lastToken() {
    Matcher matcher = TOKEN_IN_LINK.matcher(emails.sent.getLast().textBody());
    assertThat(matcher.find()).isTrue();
    return matcher.group(1);
  }

  private boolean isVerified(String email) {
    return Boolean.TRUE.equals(jdbc.queryForObject(
        "select email_verified_at is not null from users where email = ?", Boolean.class, email));
  }

}

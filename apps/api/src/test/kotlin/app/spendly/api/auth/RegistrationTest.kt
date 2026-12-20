package app.spendly.api.auth

import app.spendly.api.TestcontainersConfig
import app.spendly.api.auth.token.OpaqueTokens
import app.spendly.api.email.EmailMessage
import app.spendly.api.email.EmailSender
import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers.hasItem
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import org.springframework.context.annotation.Primary
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.jdbc.core.queryForList
import org.springframework.jdbc.core.queryForObject
import org.springframework.security.crypto.password.PasswordEncoder
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.post

private val TOKEN_IN_LINK = Regex("token=([A-Za-z0-9_-]+)")

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class, RegistrationTest.CapturingEmailConfig::class)
class RegistrationTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val passwordEncoder: PasswordEncoder,
    @Autowired private val emails: CapturingEmailSender,
) {

    @TestConfiguration(proxyBeanMethods = false)
    class CapturingEmailConfig {

        @Bean
        @Primary
        fun capturingEmailSender() = CapturingEmailSender()
    }

    class CapturingEmailSender : EmailSender {

        val sent = mutableListOf<EmailMessage>()

        @Synchronized
        override fun send(message: EmailMessage) {
            sent += message
        }
    }

    @BeforeEach
    fun clean() {
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
        emails.sent.clear()
    }

    @Test
    fun `registers user with BCrypt hash and sends verification email`() {
        register("  Gildo  ", "Gildo@Example.com", "senha-forte-123").andExpect {
            status { isCreated() }
            jsonPath("$.id") { isNotEmpty() }
            jsonPath("$.name") { value("Gildo") }
            jsonPath("$.email") { value("gildo@example.com") }
            jsonPath("$.emailVerified") { value(false) }
            jsonPath("$.password") { doesNotExist() }
        }

        val hash = jdbc.queryForObject<String>("select password_hash from users where email = 'gildo@example.com'")
        assertThat(hash).startsWith("$2").doesNotContain("senha-forte-123")
        assertThat(passwordEncoder.matches("senha-forte-123", hash)).isTrue()

        assertThat(emails.sent).singleElement().satisfies({ email ->
            assertThat(email.to).isEqualTo("gildo@example.com")
            assertThat(email.textBody).contains("verificar-email?token=")
        })
    }

    @Test
    fun `stores only the hash of the verification token`() {
        register("Gildo", "gildo@example.com", "senha-forte-123").andExpect { status { isCreated() } }
        val token = lastToken()

        val stored = jdbc.queryForList<String>("select token_hash from email_verification_tokens")
        assertThat(stored).containsExactly(OpaqueTokens.hash(token)).doesNotContain(token)
    }

    @Test
    fun `rejects duplicate email ignoring case`() {
        register("Gildo", "gildo@example.com", "senha-forte-123").andExpect { status { isCreated() } }

        register("Outro", "GILDO@example.com", "outra-senha-456").andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("EMAIL_ALREADY_REGISTERED") }
        }
        assertThat(jdbc.queryForObject<Int>("select count(*) from users")).isEqualTo(1)
    }

    @Test
    fun `validates name, email and password`() {
        register("", "nao-e-email", "curta").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
            jsonPath("$.errors[*].field") { value(hasItem("name")) }
            jsonPath("$.errors[*].field") { value(hasItem("email")) }
            jsonPath("$.errors[*].field") { value(hasItem("password")) }
        }
    }

    @Test
    fun `rejects missing fields as validation failure`() {
        mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = "{}"
        }.andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
            jsonPath("$.errors[*].field") { value(hasItem("password")) }
        }
    }

    @Test
    fun `rejects password longer than BCrypt limit in bytes`() {
        register("Gildo", "gildo@example.com", "ç".repeat(37)).andExpect {
            status { isBadRequest() }
            jsonPath("$.errors[0].field") { value("password") }
        }

        register("Gildo", "gildo@example.com", "ç".repeat(36)).andExpect { status { isCreated() } }
    }

    @Test
    fun `confirms email once with valid token`() {
        register("Gildo", "gildo@example.com", "senha-forte-123").andExpect { status { isCreated() } }
        val token = lastToken()

        confirm(token).andExpect { status { isNoContent() } }
        assertThat(isVerified("gildo@example.com")).isTrue()

        confirm(token).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_VERIFICATION_TOKEN") }
        }
    }

    @Test
    fun `rejects unknown token`() {
        confirm("token-que-nao-existe").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_VERIFICATION_TOKEN") }
        }
    }

    @Test
    fun `rejects expired token`() {
        register("Gildo", "gildo@example.com", "senha-forte-123").andExpect { status { isCreated() } }
        val token = lastToken()
        jdbc.update("update email_verification_tokens set expires_at = now() - interval '1 minute'")

        confirm(token).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_VERIFICATION_TOKEN") }
        }
        assertThat(isVerified("gildo@example.com")).isFalse()
    }

    @Test
    fun `resend issues new token and invalidates the previous one`() {
        register("Gildo", "gildo@example.com", "senha-forte-123").andExpect { status { isCreated() } }
        val first = lastToken()
        jdbc.update("update email_verification_tokens set created_at = now() - interval '2 minutes'")

        resend("GILDO@example.com").andExpect { status { isAccepted() } }
        val second = lastToken()

        assertThat(second).isNotEqualTo(first)
        confirm(first).andExpect { status { isBadRequest() } }
        confirm(second).andExpect { status { isNoContent() } }
    }

    @Test
    fun `resend respects cooldown`() {
        register("Gildo", "gildo@example.com", "senha-forte-123").andExpect { status { isCreated() } }

        resend("gildo@example.com").andExpect { status { isAccepted() } }

        assertThat(emails.sent).hasSize(1)
    }

    @Test
    fun `resend answers the same for unknown or verified email`() {
        resend("ninguem@example.com").andExpect { status { isAccepted() } }

        register("Gildo", "gildo@example.com", "senha-forte-123").andExpect { status { isCreated() } }
        confirm(lastToken()).andExpect { status { isNoContent() } }
        jdbc.update("update email_verification_tokens set created_at = now() - interval '2 minutes'")
        resend("gildo@example.com").andExpect { status { isAccepted() } }

        assertThat(emails.sent).hasSize(1)
    }

    @Test
    fun `other endpoints still require authentication`() {
        mvc.post("/v1/auth/qualquer") {
            contentType = MediaType.APPLICATION_JSON
            content = "{}"
        }.andExpect { status { isUnauthorized() } }
    }

    private fun register(name: String, email: String, password: String): ResultActionsDsl =
        mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "$password"}"""
        }

    private fun confirm(token: String): ResultActionsDsl =
        mvc.post("/v1/auth/email-verification/confirm") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"token": "$token"}"""
        }

    private fun resend(email: String): ResultActionsDsl =
        mvc.post("/v1/auth/email-verification/resend") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"email": "$email"}"""
        }

    private fun lastToken(): String {
        val match = TOKEN_IN_LINK.find(emails.sent.last().textBody)
        assertThat(match).isNotNull()
        return match!!.groupValues[1]
    }

    private fun isVerified(email: String): Boolean =
        jdbc.queryForObject<Boolean>("select email_verified_at is not null from users where email = ?", email) == true
}

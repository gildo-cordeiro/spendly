package app.spendly.api.auth

import app.spendly.api.TestcontainersConfig
import app.spendly.api.auth.token.OpaqueTokens
import app.spendly.api.email.EmailMessage
import app.spendly.api.email.EmailSender
import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers.hasItem
import org.junit.jupiter.api.AfterEach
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
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.post

private val TOKEN_IN_LINK = Regex("token=([A-Za-z0-9_-]+)")

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class, PasswordResetTest.CapturingEmailConfig::class)
class PasswordResetTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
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
    @AfterEach
    fun clean() {
        jdbc.update("delete from password_reset_tokens")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
        emails.sent.clear()
    }

    @Test
    fun `request answers 202 and sends a link only for existing accounts`() {
        registerUser()
        emails.sent.clear()

        request("gildo@example.com").andExpect { status { isAccepted() } }
        request("ninguem@example.com").andExpect { status { isAccepted() } }

        assertThat(emails.sent).singleElement().satisfies({ email ->
            assertThat(email.to).isEqualTo("gildo@example.com")
            assertThat(email.textBody).contains("redefinir-senha?token=")
        })
    }

    @Test
    fun `stores only the hash of the token`() {
        registerUser()
        request("gildo@example.com").andExpect { status { isAccepted() } }
        val token = lastToken()

        val stored = jdbc.queryForList<String>("select token_hash from password_reset_tokens")
        assertThat(stored).containsExactly(OpaqueTokens.hash(token)).doesNotContain(token)
    }

    @Test
    fun `new password replaces the old one`() {
        registerUser()
        request("gildo@example.com")
        confirm(lastToken(), "nova-senha-456").andExpect { status { isNoContent() } }

        login("gildo@example.com", "senha-forte-123").andExpect { status { isUnauthorized() } }
        login("gildo@example.com", "nova-senha-456").andExpect { status { isOk() } }
    }

    @Test
    fun `token works only once`() {
        registerUser()
        request("gildo@example.com")
        val token = lastToken()

        confirm(token, "nova-senha-456").andExpect { status { isNoContent() } }
        confirm(token, "outra-senha-789").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_PASSWORD_RESET_TOKEN") }
        }
        login("gildo@example.com", "nova-senha-456").andExpect { status { isOk() } }
    }

    @Test
    fun `rejects unknown and expired tokens`() {
        registerUser()
        confirm("token-que-nao-existe", "nova-senha-456").andExpect { status { isBadRequest() } }

        request("gildo@example.com")
        val token = lastToken()
        jdbc.update("update password_reset_tokens set expires_at = now() - interval '1 second'")
        confirm(token, "nova-senha-456").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_PASSWORD_RESET_TOKEN") }
        }
        login("gildo@example.com", "senha-forte-123").andExpect { status { isOk() } }
    }

    @Test
    fun `a new request invalidates the previous token`() {
        registerUser()
        request("gildo@example.com")
        val first = lastToken()
        jdbc.update("update password_reset_tokens set created_at = now() - interval '2 minutes'")
        request("gildo@example.com")
        val second = lastToken()

        assertThat(second).isNotEqualTo(first)
        confirm(first, "nova-senha-456").andExpect { status { isBadRequest() } }
        confirm(second, "nova-senha-456").andExpect { status { isNoContent() } }
    }

    @Test
    fun `request respects cooldown`() {
        registerUser()
        emails.sent.clear()

        request("gildo@example.com").andExpect { status { isAccepted() } }
        request("gildo@example.com").andExpect { status { isAccepted() } }

        assertThat(emails.sent).hasSize(1)
    }

    @Test
    fun `changing the password revokes every session and refresh token`() {
        registerUser()
        val phone = loginTokens("gildo@example.com", "senha-forte-123")
        val browser = loginTokens("gildo@example.com", "senha-forte-123")

        request("gildo@example.com")
        confirm(lastToken(), "nova-senha-456").andExpect { status { isNoContent() } }

        listOf(phone, browser).forEach { refreshToken ->
            refresh(refreshToken).andExpect {
                status { isUnauthorized() }
                jsonPath("$.code") { value("INVALID_REFRESH_TOKEN") }
            }
        }
        assertThat(jdbc.queryForObject<Int>("select count(*) from auth_sessions where revoked_at is null")).isZero()
    }

    @Test
    fun `validates the new password and the email`() {
        confirm("qualquer", "curta").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
            jsonPath("$.errors[*].field") { value(hasItem("newPassword")) }
        }
        request("nao-e-email").andExpect {
            status { isBadRequest() }
            jsonPath("$.errors[*].field") { value(hasItem("email")) }
        }
    }

    private fun registerUser() {
        mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "Gildo", "email": "gildo@example.com", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }
    }

    private fun request(email: String): ResultActionsDsl =
        mvc.post("/v1/auth/password-reset/request") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"email": "$email"}"""
        }

    private fun confirm(token: String, newPassword: String): ResultActionsDsl =
        mvc.post("/v1/auth/password-reset/confirm") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"token": "$token", "newPassword": "$newPassword"}"""
        }

    private fun login(email: String, password: String): ResultActionsDsl =
        mvc.post("/v1/auth/login") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"email": "$email", "password": "$password"}"""
        }

    private fun loginTokens(email: String, password: String): String {
        var refreshToken = ""
        login(email, password).andExpect { status { isOk() } }.andReturn().response.contentAsString.let {
            refreshToken = Regex("\"refreshToken\":\"([^\"]+)\"").find(it)!!.groupValues[1]
        }
        return refreshToken
    }

    private fun refresh(refreshToken: String): ResultActionsDsl =
        mvc.post("/v1/auth/refresh") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"refreshToken": "$refreshToken"}"""
        }

    private fun lastToken(): String {
        val match = TOKEN_IN_LINK.find(emails.sent.last().textBody)
        assertThat(match).isNotNull()
        return match!!.groupValues[1]
    }
}

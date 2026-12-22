package app.spendly.api.auth

import app.spendly.api.TestcontainersConfig
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.post

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class LoginThrottleTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
) {
    @BeforeEach
    fun setUp() {
        cleanUp()
        mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "Gildo", "email": "throttle@example.com", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }
    }

    @AfterEach
    fun cleanUp() {
        jdbc.update("delete from login_attempts")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
    }

    @Test
    fun `bloqueia depois de cinco senhas erradas, mesmo com a senha certa`() {
        repeat(5) {
            login("errada-$it").andExpect { status { isUnauthorized() } }
        }
        login("senha-forte-123").andExpect {
            status { isTooManyRequests() }
            jsonPath("$.code") { value("TOO_MANY_LOGIN_ATTEMPTS") }
        }
    }

    @Test
    fun `login certo zera a contagem`() {
        repeat(4) { login("errada-$it").andExpect { status { isUnauthorized() } } }
        login("senha-forte-123").andExpect { status { isOk() } }
        repeat(4) { login("errada-$it").andExpect { status { isUnauthorized() } } }
        login("senha-forte-123").andExpect { status { isOk() } }
    }

    @Test
    fun `e-mail que nao existe tambem conta e responde igual`() {
        repeat(5) {
            mvc.post("/v1/auth/login") {
                contentType = MediaType.APPLICATION_JSON
                content = """{"email":"ninguem@example.com","password":"qualquer-coisa-1"}"""
            }.andExpect { status { isUnauthorized() } }
        }
        mvc.post("/v1/auth/login") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"email":"ninguem@example.com","password":"qualquer-coisa-1"}"""
        }.andExpect { status { isTooManyRequests() } }
    }

    private fun login(password: String) = mvc.post("/v1/auth/login") {
        contentType = MediaType.APPLICATION_JSON
        content = """{"email":"throttle@example.com","password":"$password"}"""
    }
}

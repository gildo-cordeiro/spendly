package app.spendly.api.auth

import app.spendly.api.TestcontainersConfig
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post

@SpringBootTest(
    properties = [
        "spendly.auth.rate-limit.login-limit=3",
        "spendly.auth.rate-limit.register-limit=2",
        "spendly.auth.rate-limit.email-limit=2",
        "spendly.auth.rate-limit.oauth-register-limit=2",
        "spendly.auth.rate-limit.oauth-token-limit=2",
        "spendly.auth.rate-limit.proxy-secret=segredo-do-proxy",
    ],
)
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class AuthRateLimitTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
) {
    @AfterEach
    fun cleanUp() {
        jdbc.update("delete from login_attempts")
        jdbc.update("delete from oauth_clients")
    }

    @Test
    fun `login passa do limite por IP e responde 429 com Retry-After em Problem Details`() {
        repeat(3) { login(ip = "203.0.113.10", email = "a$it@example.com").andExpect { status { isUnauthorized() } } }
        login(ip = "203.0.113.10", email = "a9@example.com").andExpect {
            status { isTooManyRequests() }
            header { exists("Retry-After") }
            jsonPath("$.code") { value("TOO_MANY_REQUESTS") }
        }
    }

    @Test
    fun `o limite de um IP nao atinge outro`() {
        repeat(4) { login(ip = "203.0.113.20", email = "b$it@example.com") }
        login(ip = "203.0.113.21", email = "b9@example.com").andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `IP forjado no comeco do X-Forwarded-For nao burla o limite`() {
        repeat(3) { login(ip = "203.0.113.30", email = "c$it@example.com", spoofed = "10.$it.0.1") }
        login(ip = "203.0.113.30", email = "c9@example.com", spoofed = "10.99.0.1").andExpect {
            status { isTooManyRequests() }
        }
    }

    @Test
    fun `a web usa o IP que o proxy informa junto do segredo e ignora o cabecalho sem ele`() {
        repeat(4) { login(ip = "104.16.0.1", email = "d$it@example.com", clientIp = "198.51.100.1", secret = "segredo-do-proxy", path = "/v1/auth/web/login") }
        login(ip = "104.16.0.1", email = "d9@example.com", clientIp = "198.51.100.1", secret = "segredo-do-proxy", path = "/v1/auth/web/login")
            .andExpect { status { isTooManyRequests() } }
        login(ip = "104.16.0.1", email = "d8@example.com", clientIp = "198.51.100.2", secret = "segredo-do-proxy", path = "/v1/auth/web/login")
            .andExpect { status { isUnauthorized() } }
        repeat(4) { login(ip = "203.0.113.40", email = "e$it@example.com", clientIp = "198.51.100.50$it") }
        login(ip = "203.0.113.40", email = "e9@example.com", clientIp = "198.51.100.77")
            .andExpect { status { isTooManyRequests() } }
    }

    @Test
    fun `cadastro e reenvio de e-mail tem limites proprios`() {
        repeat(2) { post("/v1/auth/register", "203.0.113.50", """{"name":"X","email":"f$it@example.com","password":"curta"}""") }
        post("/v1/auth/register", "203.0.113.50", """{"name":"X","email":"f9@example.com","password":"curta"}""")
            .andExpect { status { isTooManyRequests() } }
        repeat(2) { post("/v1/auth/email-verification/resend", "203.0.113.50", """{"email":"g@example.com"}""").andExpect { status { isAccepted() } } }
        post("/v1/auth/email-verification/resend", "203.0.113.50", """{"email":"g@example.com"}""").andExpect { status { isTooManyRequests() } }
        post("/v1/auth/password-reset/request", "203.0.113.50", """{"email":"g@example.com"}""").andExpect { status { isTooManyRequests() } }
    }

    @Test
    fun `registro de cliente OAuth tem limite por IP`() {
        repeat(2) { registerOAuthClient("203.0.113.60").andExpect { status { isCreated() } } }
        registerOAuthClient("203.0.113.60").andExpect {
            status { isTooManyRequests() }
            header { exists("Retry-After") }
        }
        registerOAuthClient("203.0.113.61").andExpect { status { isCreated() } }
    }

    @Test
    fun `troca de token do OAuth tem limite por IP`() {
        repeat(2) { oauthForm("/oauth/token", "203.0.113.70", "grant_type=refresh_token").andExpect { status { is4xxClientError() } } }
        oauthForm("/oauth/token", "203.0.113.70", "grant_type=refresh_token").andExpect { status { isTooManyRequests() } }
    }

    @Test
    fun `senha enviada em oauth authorize divide o limite do login e a pagina de autorizacao nao conta`() {
        repeat(3) { oauthForm("/oauth/authorize", "203.0.113.80", "email=x@example.com&password=y") }
        oauthForm("/oauth/authorize", "203.0.113.80", "email=x@example.com&password=y").andExpect { status { isTooManyRequests() } }
        login(ip = "203.0.113.80", email = "h@example.com").andExpect { status { isTooManyRequests() } }
        repeat(5) {
            mvc.get("/oauth/authorize") { header("X-Forwarded-For", "203.0.113.81") }.andExpect { status { is4xxClientError() } }
        }
    }

    private fun registerOAuthClient(ip: String) = post(
        "/oauth/register",
        ip,
        """{"client_name":"Claude","redirect_uris":["https://claude.ai/api/mcp/auth_callback"]}""",
    )

    private fun oauthForm(path: String, ip: String, body: String): ResultActionsDsl = mvc.post(path) {
        contentType = MediaType.APPLICATION_FORM_URLENCODED
        content = body
        header("X-Forwarded-For", ip)
    }

    private fun login(
        ip: String,
        email: String,
        spoofed: String? = null,
        clientIp: String? = null,
        secret: String? = null,
        path: String = "/v1/auth/login",
    ) = post(path, ip, """{"email":"$email","password":"qualquer-coisa-1"}""", spoofed, clientIp, secret)

    private fun post(
        path: String,
        ip: String,
        body: String,
        spoofed: String? = null,
        clientIp: String? = null,
        secret: String? = null,
    ): ResultActionsDsl = mvc.post(path) {
        contentType = MediaType.APPLICATION_JSON
        content = body
        header("X-Forwarded-For", if (spoofed != null) "$spoofed, $ip" else ip)
        if (clientIp != null) header("X-Spendly-Client-IP", clientIp)
        if (secret != null) header("X-Spendly-Proxy-Secret", secret)
    }
}

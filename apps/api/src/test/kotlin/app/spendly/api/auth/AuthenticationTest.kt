package app.spendly.api.auth

import app.spendly.api.TestcontainersConfig
import app.spendly.api.auth.token.OpaqueTokens
import java.time.Instant
import java.util.UUID
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.HttpHeaders
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.jdbc.core.queryForList
import org.springframework.jdbc.core.queryForObject
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jose.jws.MacAlgorithm
import org.springframework.security.oauth2.jwt.JwsHeader
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.security.oauth2.jwt.JwtClaimsSet
import org.springframework.security.oauth2.jwt.JwtEncoder
import org.springframework.security.oauth2.jwt.JwtEncoderParameters
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.delete
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController
import tools.jackson.databind.JsonNode
import tools.jackson.databind.ObjectMapper

private const val PASSWORD = "senha-forte-123"

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class, AuthenticationTest.WhoAmIController::class)
class AuthenticationTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val jwtEncoder: JwtEncoder,
    @Autowired private val json: ObjectMapper,
) {

    @RestController
    class WhoAmIController {

        @GetMapping("/test-whoami")
        fun whoAmI(@AuthenticationPrincipal jwt: Jwt): String? = jwt.subject
    }

    @BeforeEach
    fun clean() {
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
        register("Gildo", "gildo@example.com").andExpect { status { isCreated() } }
    }

    @Test
    fun `login returns short-lived JWT and opaque refresh token`() {
        val tokens = body(
            login("Gildo@Example.com", PASSWORD, "Pixel 8").andExpect {
                status { isOk() }
                jsonPath("$.tokenType") { value("Bearer") }
                jsonPath("$.user.email") { value("gildo@example.com") }
                jsonPath("$.user.emailVerified") { value(false) }
            },
        )

        val accessExpiresAt = Instant.parse(tokens.text("accessTokenExpiresAt"))
        assertThat(accessExpiresAt)
            .isBetween(Instant.now().plusSeconds(14 * 60), Instant.now().plusSeconds(15 * 60 + 5))
        assertThat(tokens.text("accessToken").split(".")).hasSize(3)

        val refresh = tokens.text("refreshToken")
        assertThat(refresh.split(".")).hasSize(1)
        assertThat(jdbc.queryForList<String>("select token_hash from refresh_tokens"))
            .containsExactly(OpaqueTokens.hash(refresh))
        assertThat(jdbc.queryForObject<String>("select device_name from auth_sessions")).isEqualTo("Pixel 8")
    }

    @Test
    fun `wrong password and unknown email get the same error`() {
        for ((email, password) in listOf(
            "gildo@example.com" to "senha-errada-000",
            "ninguem@example.com" to PASSWORD,
            "gildo@example.com" to "ç".repeat(40),
        )) {
            login(email, password).andExpect {
                status { isUnauthorized() }
                jsonPath("$.code") { value("INVALID_CREDENTIALS") }
            }
        }
    }

    @Test
    fun `refresh rotates tokens`() {
        val first = body(login("gildo@example.com", PASSWORD))

        val second = body(refresh(first.text("refreshToken")).andExpect { status { isOk() } })

        assertThat(second.text("refreshToken")).isNotEqualTo(first.text("refreshToken"))
        refresh(second.text("refreshToken")).andExpect { status { isOk() } }
    }

    @Test
    fun `reusing a rotated refresh token revokes the whole session`() {
        val first = body(login("gildo@example.com", PASSWORD))
        val second = body(refresh(first.text("refreshToken")))

        refresh(first.text("refreshToken")).andExpect {
            status { isUnauthorized() }
            jsonPath("$.code") { value("INVALID_REFRESH_TOKEN") }
        }

        refresh(second.text("refreshToken")).andExpect {
            status { isUnauthorized() }
            jsonPath("$.code") { value("INVALID_REFRESH_TOKEN") }
        }
        assertThat(jdbc.queryForObject<Boolean>("select revoked_at is not null from auth_sessions")).isTrue()
    }

    @Test
    fun `reuse revokes only that device`() {
        val phone = body(login("gildo@example.com", PASSWORD, "Celular"))
        val laptop = body(login("gildo@example.com", PASSWORD, "Notebook"))
        refresh(phone.text("refreshToken"))

        refresh(phone.text("refreshToken")).andExpect { status { isUnauthorized() } }

        refresh(laptop.text("refreshToken")).andExpect { status { isOk() } }
    }

    @Test
    fun `public routes ignore an expired access token`() {
        val tokens = body(login("gildo@example.com", PASSWORD))
        val expired = jwt(UUID.randomUUID(), Instant.now().minusSeconds(3600), Instant.now().minusSeconds(1800))

        mvc.post("/v1/auth/refresh") {
            header(HttpHeaders.AUTHORIZATION, "Bearer $expired")
            contentType = MediaType.APPLICATION_JSON
            content = """{"refreshToken": "${tokens.text("refreshToken")}"}"""
        }.andExpect { status { isOk() } }
        mvc.get("/health") { header(HttpHeaders.AUTHORIZATION, "Bearer $expired") }
            .andExpect { status { isOk() } }
    }

    @Test
    fun `expired or unknown refresh token is rejected`() {
        val tokens = body(login("gildo@example.com", PASSWORD))
        jdbc.update("update refresh_tokens set expires_at = now() - interval '1 minute'")

        refresh(tokens.text("refreshToken")).andExpect { status { isUnauthorized() } }
        refresh("nao-existe").andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `logout revokes the device session`() {
        val tokens = body(login("gildo@example.com", PASSWORD))

        logout(tokens.text("refreshToken")).andExpect { status { isNoContent() } }

        refresh(tokens.text("refreshToken")).andExpect { status { isUnauthorized() } }
        logout("nao-existe").andExpect { status { isNoContent() } }
    }

    @Test
    fun `lists and revokes own sessions`() {
        val phone = body(login("gildo@example.com", PASSWORD, "Celular"))
        val laptop = body(login("gildo@example.com", PASSWORD, "Notebook"))
        val phoneAccess = phone.text("accessToken")

        val sessions = body(
            mvc.get("/v1/auth/sessions") { header(HttpHeaders.AUTHORIZATION, "Bearer $phoneAccess") }.andExpect {
                status { isOk() }
                jsonPath("$.length()") { value(2) }
            },
        )
        val (laptopSessions, phoneSessions) = sessions.partition { it.text("deviceName") == "Notebook" }
        assertThat(laptopSessions.single()["current"].asBoolean()).isFalse()
        assertThat(phoneSessions.single()["current"].asBoolean()).isTrue()
        val laptopSessionId = laptopSessions.single().text("id")

        mvc.delete("/v1/auth/sessions/$laptopSessionId") { header(HttpHeaders.AUTHORIZATION, "Bearer $phoneAccess") }
            .andExpect { status { isNoContent() } }

        refresh(laptop.text("refreshToken")).andExpect { status { isUnauthorized() } }
        mvc.get("/v1/auth/sessions") { header(HttpHeaders.AUTHORIZATION, "Bearer $phoneAccess") }
            .andExpect { jsonPath("$.length()") { value(1) } }
    }

    @Test
    fun `cannot revoke another user's session`() {
        val gildo = body(login("gildo@example.com", PASSWORD))
        register("Outra", "outra@example.com")
        val other = body(login("outra@example.com", PASSWORD))
        val otherSessionId = jdbc.queryForObject<String>(
            "select s.id::text from auth_sessions s join users u on u.id = s.user_id where u.email = 'outra@example.com'",
        )

        mvc.delete("/v1/auth/sessions/$otherSessionId") {
            header(HttpHeaders.AUTHORIZATION, "Bearer ${gildo.text("accessToken")}")
        }.andExpect { status { isNotFound() } }
        refresh(other.text("refreshToken")).andExpect { status { isOk() } }
    }

    @Test
    fun `account returns the logged user`() {
        val tokens = body(login("gildo@example.com", PASSWORD))

        mvc.get("/v1/account") { header(HttpHeaders.AUTHORIZATION, "Bearer ${tokens.text("accessToken")}") }
            .andExpect {
                status { isOk() }
                jsonPath("$.email") { value("gildo@example.com") }
            }
        mvc.get("/v1/account").andExpect {
            status { isUnauthorized() }
            jsonPath("$.code") { value("UNAUTHORIZED") }
        }
    }

    @Test
    fun `protected endpoints validate the JWT without the database`() {
        val userNotInDatabase = UUID.randomUUID()
        val token = jwt(userNotInDatabase, Instant.now(), Instant.now().plusSeconds(60))

        mvc.get("/v1/test-whoami") { header(HttpHeaders.AUTHORIZATION, "Bearer $token") }.andExpect {
            status { isOk() }
            content { string(userNotInDatabase.toString()) }
        }
    }

    @Test
    fun `rejects expired, tampered or foreign issuer JWT`() {
        val user = UUID.randomUUID()
        val expired = jwt(user, Instant.now().minusSeconds(3600), Instant.now().minusSeconds(1800))
        val foreign = jwt(user, Instant.now(), Instant.now().plusSeconds(60), issuer = "outro-emissor")
        val valid = jwt(user, Instant.now(), Instant.now().plusSeconds(60))
        val tampered = valid.substringBeforeLast('.') + ".assinatura-invalida"

        for (token in listOf(expired, foreign, tampered, "nao-e-jwt")) {
            mvc.get("/v1/test-whoami") { header(HttpHeaders.AUTHORIZATION, "Bearer $token") }.andExpect {
                status { isUnauthorized() }
                jsonPath("$.code") { value("UNAUTHORIZED") }
            }
        }
    }

    private fun jwt(subject: UUID, issuedAt: Instant, expiresAt: Instant, issuer: String = "spendly-api"): String {
        val claims = JwtClaimsSet.builder()
            .issuer(issuer)
            .subject(subject.toString())
            .issuedAt(issuedAt)
            .expiresAt(expiresAt)
            .build()
        return jwtEncoder.encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims))
            .tokenValue
    }

    private fun register(name: String, email: String): ResultActionsDsl =
        mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "$PASSWORD"}"""
        }

    private fun login(email: String, password: String, deviceName: String? = null): ResultActionsDsl {
        val device = deviceName?.let { """, "deviceName": "$it"""" }.orEmpty()
        return mvc.post("/v1/auth/login") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"email": "$email", "password": "$password"$device}"""
        }
    }

    private fun refresh(token: String): ResultActionsDsl =
        mvc.post("/v1/auth/refresh") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"refreshToken": "$token"}"""
        }

    private fun logout(token: String): ResultActionsDsl =
        mvc.post("/v1/auth/logout") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"refreshToken": "$token"}"""
        }

    private fun body(result: ResultActionsDsl): JsonNode =
        json.readTree(result.andReturn().response.contentAsString)

    private fun JsonNode.text(field: String): String = this[field].asString()
}

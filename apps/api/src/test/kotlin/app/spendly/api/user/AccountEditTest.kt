package app.spendly.api.user

import app.spendly.api.TestcontainersConfig
import java.util.UUID
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.jdbc.core.queryForObject
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.patch
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import tools.jackson.databind.ObjectMapper

private const val PASSWORD = "senha-forte-123"

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class AccountEditTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    private lateinit var gildo: UUID

    @BeforeEach
    fun setUp() {
        clean()
        gildo = register("Gildo", "gildo@example.com")
    }

    @AfterEach
    fun clean() {
        listOf(
            "expense_installments", "expenses", "incomes", "monthly_plans", "categories",
            "shared_account_invitations", "shared_account_members", "shared_accounts",
            "refresh_tokens", "auth_sessions", "email_verification_tokens", "users",
        ).forEach { jdbc.update("delete from $it") }
    }

    @Test
    fun `edita o nome e tira espacos das pontas`() {
        patch("""{"name": "  Gildo Cordeiro  "}""").andExpect {
            status { isOk() }
            jsonPath("$.name") { value("Gildo Cordeiro") }
            jsonPath("$.email") { value("gildo@example.com") }
        }
    }

    @Test
    fun `rejeita nome vazio ou grande demais`() {
        listOf("""{"name": "  "}""", """{"name": "${"a".repeat(101)}"}""", "{}")
            .forEach { patch(it).andExpect { status { isBadRequest() } } }
    }

    @Test
    fun `troca a senha e o login passa a valer com a nova`() {
        changePassword(PASSWORD, "outra-senha-456").andExpect { status { isNoContent() } }

        login("gildo@example.com", "outra-senha-456").andExpect { status { isOk() } }
        login("gildo@example.com", PASSWORD).andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `senha atual errada nao troca nada e sai com codigo proprio`() {
        changePassword("senha-errada-000", "outra-senha-456").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_CURRENT_PASSWORD") }
        }

        login("gildo@example.com", PASSWORD).andExpect { status { isOk() } }
    }

    @Test
    fun `nova senha fraca e rejeitada`() {
        changePassword(PASSWORD, "curta").andExpect { status { isBadRequest() } }
    }

    @Test
    fun `encerra as sessoes dos outros aparelhos e mantem a de quem trocou`() {
        login("gildo@example.com", PASSWORD)
        login("gildo@example.com", PASSWORD)
        val current = jdbc.queryForObject<UUID>("select id from auth_sessions order by created_at limit 1")

        mvc.put("/v1/account/password") {
            with(jwt().jwt { it.subject(gildo.toString()).claim("sid", current.toString()) })
            contentType = MediaType.APPLICATION_JSON
            content = """{"currentPassword": "$PASSWORD", "newPassword": "outra-senha-456"}"""
        }.andExpect { status { isNoContent() } }

        assertThat(jdbc.queryForObject<Int>("select count(*) from auth_sessions where revoked_at is null")).isEqualTo(1)
        assertThat(jdbc.queryForObject<Boolean>("select revoked_at is null from auth_sessions where id = ?", current))
            .isTrue()
    }

    @Test
    fun `refresh token de outro aparelho deixa de valer depois da troca`() {
        val other = json.readTree(
            login("gildo@example.com", PASSWORD).andReturn().response.contentAsString,
        )["refreshToken"].asString()

        changePassword(PASSWORD, "outra-senha-456").andExpect { status { isNoContent() } }

        mvc.post("/v1/auth/refresh") {
            contentType = MediaType.APPLICATION_JSON
            content = ${'"'}${'"'}${'"'}{"refreshToken": "${'$'}other"}${'"'}${'"'}${'"'}
        }.andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `erros repetidos na senha atual bloqueiam novas tentativas`() {
        repeat(5) { changePassword("senha-errada-000", "outra-senha-456") }

        changePassword(PASSWORD, "outra-senha-456").andExpect { status { isTooManyRequests() } }
    }

    @Test
    fun `exige autenticacao`() {
        mvc.patch("/v1/account") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "X"}"""
        }.andExpect { status { isUnauthorized() } }
        mvc.put("/v1/account/password") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"currentPassword": "a", "newPassword": "outra-senha-456"}"""
        }.andExpect { status { isUnauthorized() } }
    }

    private fun patch(body: String): ResultActionsDsl = mvc.patch("/v1/account") {
        with(asUser())
        contentType = MediaType.APPLICATION_JSON
        content = body
    }

    private fun changePassword(current: String, new: String): ResultActionsDsl = mvc.put("/v1/account/password") {
        with(asUser())
        contentType = MediaType.APPLICATION_JSON
        content = """{"currentPassword": "$current", "newPassword": "$new"}"""
    }

    private fun login(email: String, password: String): ResultActionsDsl = mvc.post("/v1/auth/login") {
        contentType = MediaType.APPLICATION_JSON
        content = """{"email": "$email", "password": "$password"}"""
    }

    private fun register(name: String, email: String): UUID {
        val body = mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "$PASSWORD"}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun asUser() = jwt().jwt { it.subject(gildo.toString()) }
}

package app.spendly.api.user

import app.spendly.api.TestcontainersConfig
import java.util.UUID
import org.hamcrest.Matchers.nullValue
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class MascotPreferenceTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    private lateinit var gildo: UUID
    private lateinit var other: UUID

    @BeforeEach
    fun setUp() {
        clean()
        gildo = register("Gildo", "gildo@example.com")
        other = register("Outra", "outra@example.com")
    }

    @AfterEach
    fun clean() {
        listOf(
            "expense_installments", "expenses", "budgets", "incomes", "monthly_plans", "categories",
            "shared_account_invitations", "shared_account_members", "shared_accounts",
            "refresh_tokens", "auth_sessions", "email_verification_tokens", "users",
        ).forEach { jdbc.update("delete from $it") }
    }

    @Test
    fun `usuario novo ainda nao escolheu o mascote`() {
        get(gildo).andExpect { jsonPath("$.mascot") { value(nullValue()) } }
    }

    @Test
    fun `escolhe e troca o mascote sem mexer nas outras preferencias`() {
        put(gildo, """{"incomeTrackingEnabled": true}""").andExpect { status { isOk() } }

        put(gildo, """{"mascot": {"character": "PENNY", "color": "#7058c8"}}""").andExpect {
            status { isOk() }
            jsonPath("$.mascot.character") { value("PENNY") }
            jsonPath("$.mascot.color") { value("#7058C8") }
            jsonPath("$.incomeTrackingEnabled") { value(true) }
        }
        put(gildo, """{"mascot": {"character": "MAX", "color": "#70C6A5"}}""").andExpect {
            jsonPath("$.mascot.character") { value("MAX") }
            jsonPath("$.mascot.color") { value("#70C6A5") }
        }
        get(gildo).andExpect {
            jsonPath("$.mascot.character") { value("MAX") }
            jsonPath("$.incomeTrackingEnabled") { value(true) }
        }
    }

    @Test
    fun `alterar so a preferencia de receitas nao apaga o mascote`() {
        put(gildo, """{"mascot": {"character": "PENNY", "color": "#5487CC"}}""")

        put(gildo, """{"incomeTrackingEnabled": true}""").andExpect {
            jsonPath("$.mascot.character") { value("PENNY") }
            jsonPath("$.mascot.color") { value("#5487CC") }
            jsonPath("$.incomeTrackingEnabled") { value(true) }
        }
    }

    @Test
    fun `altera receitas e mascote na mesma chamada`() {
        put(gildo, """{"incomeTrackingEnabled": true, "mascot": {"character": "MAX", "color": "#EF858C"}}""")
            .andExpect {
                jsonPath("$.incomeTrackingEnabled") { value(true) }
                jsonPath("$.mascot.character") { value("MAX") }
            }
    }

    @Test
    fun `erro de validacao sai como problema com codigo`() {
        put(gildo, """{"mascot": {"character": "PENNY", "color": "#123456"}}""").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
        }
    }

    @Test
    fun `a escolha de um usuario nao aparece para outro`() {
        put(gildo, """{"mascot": {"character": "PENNY", "color": "#A99AE8"}}""")

        get(other).andExpect { jsonPath("$.mascot") { value(nullValue()) } }
    }

    @Test
    fun `aceita todas as combinacoes de personagem e cor oficiais`() {
        val colors = listOf("#7058C8", "#A99AE8", "#5487CC", "#70C6A5", "#F4C56E", "#EF858C")
        for (character in listOf("PENNY", "MAX")) {
            for (color in colors) {
                put(gildo, """{"mascot": {"character": "$character", "color": "$color"}}""")
                    .andExpect { status { isOk() } }
            }
        }
    }

    @Test
    fun `rejeita cor fora das oficiais, formato invalido, personagem desconhecido e corpo vazio`() {
        listOf(
            """{"mascot": {"character": "PENNY", "color": "#123456"}}""",
            """{"mascot": {"character": "PENNY", "color": "roxo"}}""",
            """{"mascot": {"character": "REX", "color": "#7058C8"}}""",
            """{"mascot": {"color": "#7058C8"}}""",
            """{"mascot": {"character": "MAX"}}""",
            "{}",
        ).forEach { body -> put(gildo, body).andExpect { status { isBadRequest() } } }

        get(gildo).andExpect { jsonPath("$.mascot") { value(nullValue()) } }
    }

    @Test
    fun `exige autenticacao`() {
        mvc.put("/v1/account/preferences") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"mascot": {"character": "MAX", "color": "#7058C8"}}"""
        }.andExpect { status { isUnauthorized() } }
    }

    private fun get(user: UUID): ResultActionsDsl = mvc.get("/v1/account/preferences") { with(asUser(user)) }

    private fun put(user: UUID, body: String): ResultActionsDsl =
        mvc.put("/v1/account/preferences") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body
        }

    private fun register(name: String, email: String): UUID {
        val body = mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun asUser(user: UUID) = jwt().jwt { it.subject(user.toString()) }
}

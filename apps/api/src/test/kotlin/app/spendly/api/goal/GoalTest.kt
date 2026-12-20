package app.spendly.api.goal

import app.spendly.api.TestcontainersConfig
import java.time.LocalDate
import java.util.UUID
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
import org.springframework.test.web.servlet.delete
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class GoalTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    private lateinit var gildo: UUID
    private lateinit var parceira: UUID

    @BeforeEach
    fun setUp() {
        clean()
        gildo = register("Gildo", "gildo@example.com")
        parceira = register("Parceira", "parceira@example.com")
    }

    @AfterEach
    fun clean() {
        listOf(
            "goal_contributions", "goals", "expense_installments", "expenses", "budgets", "incomes",
            "monthly_plans", "categories", "shared_account_invitations", "shared_account_members",
            "shared_accounts", "refresh_tokens", "auth_sessions", "email_verification_tokens", "users",
        ).forEach { jdbc.update("delete from $it") }
    }

    @Test
    fun `cria meta, registra aportes e acompanha o progresso`() {
        val id = createGoal(gildo, "Viagem", 100000, "2099-01-01")

        contribute(gildo, id, 25000, "2026-12-01").andExpect {
            status { isCreated() }
            jsonPath("$.goal.savedCents") { value(25000) }
            jsonPath("$.goal.remainingCents") { value(75000) }
            jsonPath("$.goal.progressBasisPoints") { value(2500) }
            jsonPath("$.goal.status") { value("IN_PROGRESS") }
            jsonPath("$.contributions[0].registeredByName") { value("Gildo") }
        }

        mvc.get("/v1/goals") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].savedCents") { value(25000) }
        }
    }

    @Test
    fun `meta atingida limita o progresso a 100 por cento`() {
        val id = createGoal(gildo, "Reserva", 50000, null)
        contribute(gildo, id, 40000, "2026-12-01")
        contribute(gildo, id, 30000, "2026-12-02").andExpect {
            jsonPath("$.goal.progressBasisPoints") { value(10000) }
            jsonPath("$.goal.remainingCents") { value(0) }
            jsonPath("$.goal.status") { value("ACHIEVED") }
        }
    }

    @Test
    fun `prazo vencido sem atingir a meta fica atrasada`() {
        val past = LocalDate.now().minusDays(3).toString()
        val id = createGoal(gildo, "Curso", 50000, past)
        contribute(gildo, id, 10000, "2026-12-01").andExpect { jsonPath("$.goal.status") { value("OVERDUE") } }
    }

    @Test
    fun `remover aporte devolve o progresso`() {
        val id = createGoal(gildo, "Carro", 100000, null)
        val body = contribute(gildo, id, 20000, "2026-12-01").andReturn().response.contentAsString
        val contributionId = json.readTree(body)["contributions"][0]["id"].asString()

        mvc.delete("/v1/goals/$id/contributions/$contributionId") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.goal.savedCents") { value(0) }
            jsonPath("$.contributions.length()") { value(0) }
        }
        mvc.delete("/v1/goals/$id/contributions/$contributionId") { with(asUser(gildo)) }
            .andExpect { status { isNotFound() } }
    }

    @Test
    fun `altera nome, valor e prazo`() {
        val id = createGoal(gildo, "Viagem", 100000, null)
        mvc.put("/v1/goals/$id") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Viagem ao Chile","targetCents":200000,"deadline":"2099-06-01"}"""
        }.andExpect {
            status { isOk() }
            jsonPath("$.goal.name") { value("Viagem ao Chile") }
            jsonPath("$.goal.targetCents") { value(200000) }
            jsonPath("$.goal.deadline") { value("2099-06-01") }
        }
    }

    @Test
    fun `meta arquivada some da lista, nao aceita aportes e pode ser reativada`() {
        val id = createGoal(gildo, "Antiga", 100000, null)
        contribute(gildo, id, 10000, "2026-12-01")

        mvc.post("/v1/goals/$id/archive") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.goal.archived") { value(true) }
        }
        mvc.get("/v1/goals") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/goals?includeArchived=true") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        contribute(gildo, id, 100, "2026-12-02").andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("GOAL_ARCHIVED") }
        }

        mvc.post("/v1/goals/$id/unarchive") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.goal.archived") { value(false) }
            jsonPath("$.goal.savedCents") { value(10000) }
        }
        contribute(gildo, id, 100, "2026-12-02").andExpect { status { isCreated() } }
    }

    @Test
    fun `valida os dados`() {
        listOf(
            """{"name":"","targetCents":1000}""",
            """{"name":"X","targetCents":0}""",
            """{"name":"X"}""",
        ).forEach { body ->
            mvc.post("/v1/goals") {
                with(asUser(gildo))
                contentType = MediaType.APPLICATION_JSON
                content = body
            }.andExpect { status { isBadRequest() } }
        }
        val id = createGoal(gildo, "Ok", 1000, null)
        contribute(gildo, id, 0, "2026-12-01").andExpect { status { isBadRequest() } }
        mvc.post("/v1/goals/$id/contributions") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"amountCents":100}"""
        }.andExpect { status { isBadRequest() } }
    }

    @Test
    fun `exige autenticacao`() {
        mvc.get("/v1/goals").andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `metas pessoais sao privadas e a do casal e vista pelos dois`() {
        val personal = createGoal(gildo, "Minha", 1000, null)
        mvc.get("/v1/goals/$personal") { with(asUser(parceira)) }.andExpect { status { isNotFound() } }
        contribute(parceira, personal, 100, "2026-12-01").andExpect { status { isNotFound() } }

        val accountId = UUID.fromString(
            json.readTree(
                mvc.post("/v1/shared-account") {
                    with(asUser(gildo))
                    contentType = MediaType.APPLICATION_JSON
                    content = """{"name": "Casa"}"""
                }.andReturn().response.contentAsString,
            )["id"].asString(),
        )
        jdbc.update(
            "insert into shared_account_members (id, shared_account_id, user_id, joined_at) values (?, ?, ?, now())",
            UUID.randomUUID(), accountId, parceira,
        )

        val couple = createGoal(gildo, "Casa propria", 500000, null, "COUPLE")
        contribute(parceira, couple, 30000, "2026-12-03", "COUPLE").andExpect {
            status { isCreated() }
            jsonPath("$.contributions[0].registeredByName") { value("Parceira") }
        }
        mvc.get("/v1/goals?profile=COUPLE") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].savedCents") { value(30000) }
        }
        mvc.get("/v1/goals") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].name") { value("Minha") }
        }
        mvc.get("/v1/goals/$personal?profile=COUPLE") { with(asUser(gildo)) }
            .andExpect { status { isNotFound() } }
    }

    private fun createGoal(user: UUID, name: String, targetCents: Long, deadline: String?, profile: String = "PERSONAL"): UUID {
        val deadlineJson = deadline?.let { "\"$it\"" } ?: "null"
        val body = mvc.post("/v1/goals?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"$name","targetCents":$targetCents,"deadline":$deadlineJson}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["goal"]["id"].asString())
    }

    private fun contribute(user: UUID, goal: UUID, amountCents: Long, date: String, profile: String = "PERSONAL"): ResultActionsDsl =
        mvc.post("/v1/goals/$goal/contributions?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"amountCents":$amountCents,"date":"$date"}"""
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

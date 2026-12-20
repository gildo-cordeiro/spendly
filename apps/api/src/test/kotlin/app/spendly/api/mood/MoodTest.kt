package app.spendly.api.mood

import app.spendly.api.TestcontainersConfig
import java.util.UUID
import org.hamcrest.Matchers.contains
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
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class MoodTest(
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
            "expense_installments", "expenses", "budgets", "incomes", "monthly_plans", "categories",
            "shared_account_invitations", "shared_account_members", "shared_accounts",
            "refresh_tokens", "auth_sessions", "email_verification_tokens", "users",
        ).forEach { jdbc.update("delete from $it") }
    }

    @Test
    fun `sem orcamento, plano ou receitas fica tranquilo e explica que nao ha dados`() {
        mood(gildo, "2026-12").andExpect {
            status { isOk() }
            jsonPath("$.mood") { value("CALM") }
            jsonPath("$.reasons[0].code") { value("NO_DATA") }
            jsonPath("$.criteria.nearLimitBasisPoints") { value(8000) }
            jsonPath("$.criteria.healthyBasisPoints") { value(5000) }
        }
    }

    @Test
    fun `o humor acompanha o quanto do orcamento foi usado`() {
        setBudget(gildo, "2026-12", 100000)

        expense(gildo, "Mercado", 40000, "2026-12-05")
        mood(gildo, "2026-12").andExpect {
            jsonPath("$.mood") { value("VERY_HAPPY") }
            jsonPath("$.message") { value("Estamos indo muito bem!") }
            jsonPath("$.reasons[0].code") { value("ON_TRACK") }
        }

        expense(gildo, "Cinema", 20000, "2026-12-06")
        mood(gildo, "2026-12").andExpect { jsonPath("$.mood") { value("CALM") } }

        expense(gildo, "Jantar", 25000, "2026-12-07")
        mood(gildo, "2026-12").andExpect {
            jsonPath("$.mood") { value("WORRIED") }
            jsonPath("$.reasons[0].code") { value("BUDGET_NEAR_LIMIT") }
            jsonPath("$.reasons[0].usedBasisPoints") { value(8500) }
            jsonPath("$.message") { value("Estamos chegando perto do nosso limite.") }
        }

        expense(gildo, "Viagem", 20000, "2026-12-08")
        mood(gildo, "2026-12").andExpect {
            jsonPath("$.mood") { value("SAD") }
            jsonPath("$.reasons[0].code") { value("BUDGET_EXCEEDED") }
            jsonPath("$.message") { value("Vamos reorganizar nosso planejamento juntos?") }
        }
    }

    @Test
    fun `grupo do 50 30 20 ultrapassado deixa o humor tristinho`() {
        expense(gildo, "Lazer", 200000, "2026-12-05", category = "Lazer")
        mvc.put("/v1/plans/2026-12") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"incomeCents": 500000}"""
        }.andExpect { status { isOk() } }

        mood(gildo, "2026-12").andExpect {
            jsonPath("$.mood") { value("SAD") }
            jsonPath("$.reasons[*].code") { value(contains("PLAN_GROUP_EXCEEDED")) }
        }
    }

    @Test
    fun `gastar mais que as receitas do mes deixa o humor tristinho`() {
        mvc.put("/v1/account/preferences") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"incomeTrackingEnabled": true}"""
        }
        mvc.post("/v1/incomes") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"Salário","amountCents":100000,"date":"2026-12-05"}"""
        }.andExpect { status { isCreated() } }
        expense(gildo, "Compras", 120000, "2026-12-06")

        mood(gildo, "2026-12").andExpect {
            jsonPath("$.mood") { value("SAD") }
            jsonPath("$.reasons[0].code") { value("INCOME_EXCEEDED") }
        }
    }

    @Test
    fun `humor pessoal e do casal nao se misturam e as mensagens mudam de tom`() {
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
        setBudget(gildo, "2026-12", 100000)
        expense(gildo, "Pessoal", 150000, "2026-12-05")

        mood(gildo, "2026-12").andExpect { jsonPath("$.mood") { value("SAD") } }
        mood(gildo, "2026-12", "COUPLE").andExpect {
            jsonPath("$.mood") { value("CALM") }
            jsonPath("$.reasons[0].code") { value("NO_DATA") }
            jsonPath("$.message") { value("Nosso planejamento está funcionando!") }
        }
        mood(parceira, "2026-12").andExpect { jsonPath("$.mood") { value("CALM") } }
    }

    @Test
    fun `exige autenticacao e valida o mes`() {
        mvc.get("/v1/mood?month=2026-12").andExpect { status { isUnauthorized() } }
        mvc.get("/v1/mood?month=dezembro") { with(asUser(gildo)) }.andExpect { status { isBadRequest() } }
        mvc.get("/v1/mood") { with(asUser(gildo)) }.andExpect { status { isBadRequest() } }
    }

    private fun mood(user: UUID, month: String, profile: String = "PERSONAL"): ResultActionsDsl =
        mvc.get("/v1/mood?month=$month&profile=$profile") { with(asUser(user)) }

    private fun setBudget(user: UUID, month: String, amountCents: Long) =
        mvc.put("/v1/budgets/$month") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"amountCents": $amountCents}"""
        }.andExpect { status { isOk() } }

    private fun expense(user: UUID, description: String, amountCents: Long, date: String, category: String = "Outros"): UUID {
        val categoryId = jdbc.queryForObject<UUID>(
            "select id from categories where user_id = ? and name = ? and shared_account_id is null",
            user,
            category,
        )
        val body = mvc.post("/v1/expenses") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"$description","amountCents":$amountCents,"categoryId":"$categoryId",
                 "paymentMethod":"PIX","date":"$date","installmentCount":1}
            """
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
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

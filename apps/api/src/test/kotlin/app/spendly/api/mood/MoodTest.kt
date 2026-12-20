package app.spendly.api.mood

import app.spendly.api.TestcontainersConfig
import app.spendly.api.config.UserTimeZone
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.time.temporal.ChronoUnit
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
            "goal_contributions", "goals", "expense_installments", "expenses", "budgets", "incomes", "monthly_plans", "categories",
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
        }.andExpect { status { isOk() } }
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
    fun `metas no ritmo deixam muito feliz, atrasadas preocupam e vencidas deixam tristinho`() {
        val today = LocalDate.now(UserTimeZone.zone)
        val thisMonth = YearMonth.from(today).toString()

        goal(gildo, "Viagem", 100000, today.plusDays(100), createdDaysAgo = 100, savedCents = 60000)
        mood(gildo, thisMonth).andExpect {
            jsonPath("$.mood") { value("VERY_HAPPY") }
            jsonPath("$.criteria.goalToleranceBasisPoints") { value(2000) }
        }

        goal(gildo, "Reserva", 100000, today.plusDays(100), createdDaysAgo = 100, savedCents = 10000)
        mood(gildo, thisMonth).andExpect {
            jsonPath("$.mood") { value("WORRIED") }
            jsonPath("$.reasons[0].code") { value("GOAL_BEHIND_SCHEDULE") }
            jsonPath("$.reasons[0].usedBasisPoints") { value(1000) }
        }

        goal(gildo, "Curso", 100000, today.minusDays(1), createdDaysAgo = 30, savedCents = 0)
        mood(gildo, thisMonth).andExpect {
            jsonPath("$.mood") { value("SAD") }
            jsonPath("$.reasons[*].code") { value(contains("GOAL_OVERDUE", "GOAL_BEHIND_SCHEDULE")) }
        }
    }

    @Test
    fun `meta alcancada, sem prazo ou arquivada nao pesa, e meses passados ignoram metas`() {
        val today = LocalDate.now(UserTimeZone.zone)
        val thisMonth = YearMonth.from(today).toString()

        goal(gildo, "Feita", 100000, today.minusDays(5), createdDaysAgo = 60, savedCents = 100000)
        goal(gildo, "Sem prazo", 100000, null, createdDaysAgo = 60, savedCents = 0)
        goal(gildo, "Arquivada", 100000, today.minusDays(5), createdDaysAgo = 60, savedCents = 0, archived = true)
        mood(gildo, thisMonth).andExpect {
            jsonPath("$.mood") { value("CALM") }
            jsonPath("$.reasons[0].code") { value("NO_DATA") }
        }

        goal(gildo, "Vencida", 100000, today.minusDays(1), createdDaysAgo = 60, savedCents = 0)
        mood(gildo, YearMonth.from(today).minusMonths(1).toString()).andExpect { jsonPath("$.mood") { value("CALM") } }
    }

    @Test
    fun `metas do casal so entram no humor do casal`() {
        val accountId = UUID.fromString(
            json.readTree(
                mvc.post("/v1/shared-account") {
                    with(asUser(gildo))
                    contentType = MediaType.APPLICATION_JSON
                    content = """{"name": "Casa"}"""
                }.andReturn().response.contentAsString,
            )["id"].asString(),
        )
        val today = LocalDate.now(UserTimeZone.zone)
        val thisMonth = YearMonth.from(today).toString()
        goal(gildo, "Casa nova", 100000, today.minusDays(1), createdDaysAgo = 60, savedCents = 0, sharedAccountId = accountId)

        mood(gildo, thisMonth).andExpect { jsonPath("$.mood") { value("CALM") } }
        mood(gildo, thisMonth, "COUPLE").andExpect {
            jsonPath("$.mood") { value("SAD") }
            jsonPath("$.reasons[0].code") { value("GOAL_OVERDUE") }
        }
    }

    @Test
    fun `limites exatos do orcamento`() {
        setBudget(gildo, "2026-12", 100000)
        fun moodAfterTotal(total: Long, expected: String) {
            jdbc.update("delete from expense_installments")
            jdbc.update("delete from expenses")
            expense(gildo, "Gasto", total, "2026-12-05")
            mood(gildo, "2026-12").andExpect { jsonPath("$.mood") { value(expected) } }
        }

        moodAfterTotal(50000, "VERY_HAPPY")
        moodAfterTotal(50010, "CALM")
        moodAfterTotal(79999, "CALM")
        moodAfterTotal(80000, "WORRIED")
        moodAfterTotal(100000, "WORRIED")
        moodAfterTotal(100001, "SAD")
    }

    @Test
    fun `grupo do plano e receitas perto do limite preocupam`() {
        mvc.put("/v1/plans/2026-12") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"incomeCents": 500000}"""
        }.andExpect { status { isOk() } }
        expense(gildo, "Lazer", 130000, "2026-12-05", category = "Lazer")

        mood(gildo, "2026-12").andExpect {
            jsonPath("$.mood") { value("WORRIED") }
            jsonPath("$.reasons[*].code") { value(contains("PLAN_GROUP_NEAR_LIMIT")) }
        }

        mvc.put("/v1/account/preferences") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"incomeTrackingEnabled": true}"""
        }.andExpect { status { isOk() } }
        mvc.post("/v1/incomes") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"Salário","amountCents":150000,"date":"2026-12-05"}"""
        }.andExpect { status { isCreated() } }
        mood(gildo, "2026-12").andExpect {
            jsonPath("$.reasons[*].code") { value(contains("PLAN_GROUP_NEAR_LIMIT", "INCOME_NEAR_LIMIT")) }
        }
    }

    @Test
    fun `controle de receitas ligado sem receitas nao conta como sinal`() {
        mvc.put("/v1/account/preferences") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"incomeTrackingEnabled": true}"""
        }.andExpect { status { isOk() } }
        expense(gildo, "Gasto", 10000, "2026-12-05")

        mood(gildo, "2026-12").andExpect { jsonPath("$.reasons[0].code") { value("NO_DATA") } }
    }

    @Test
    fun `so a parcela que vence no mes entra, inclusive na virada do ano`() {
        setBudget(gildo, "2027-01", 100000)
        val categoryId = jdbc.queryForObject<UUID>(
            "select id from categories where user_id = ? and name = 'Outros' and shared_account_id is null",
            gildo,
        )
        mvc.post("/v1/expenses") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"Sofá","amountCents":400000,"categoryId":"$categoryId",
                 "paymentMethod":"CREDIT","date":"2026-12-20","installmentCount":4}
            """
        }.andExpect { status { isCreated() } }

        mood(gildo, "2027-01").andExpect {
            jsonPath("$.mood") { value("WORRIED") }
            jsonPath("$.reasons[0].usedBasisPoints") { value(10000) }
        }
    }

    @Test
    fun `casal com dados proprios, visto pelos dois, sem contaminar o pessoal`() {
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
        mvc.put("/v1/budgets/2026-12?profile=COUPLE") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"amountCents": 100000}"""
        }.andExpect { status { isOk() } }
        val categoryId = jdbc.queryForObject<UUID>(
            "select id from categories where shared_account_id = ? and name = 'Outros'",
            accountId,
        )
        mvc.post("/v1/expenses?profile=COUPLE") {
            with(asUser(parceira))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"Mercado","amountCents":150000,"categoryId":"$categoryId",
                 "paymentMethod":"PIX","date":"2026-12-10","installmentCount":1}
            """
        }.andExpect { status { isCreated() } }

        mood(gildo, "2026-12", "COUPLE").andExpect { jsonPath("$.mood") { value("SAD") } }
        mood(parceira, "2026-12", "COUPLE").andExpect { jsonPath("$.mood") { value("SAD") } }
        mood(gildo, "2026-12").andExpect { jsonPath("$.mood") { value("CALM") } }
        mood(parceira, "2026-12").andExpect { jsonPath("$.mood") { value("CALM") } }
    }

    @Test
    fun `quem nao tem conta compartilhada nao consulta o humor do casal`() {
        mood(gildo, "2026-12", "COUPLE").andExpect { status { is4xxClientError() } }
    }

    @Test
    fun `exige autenticacao e valida o mes`() {
        mvc.get("/v1/mood?month=2026-12").andExpect { status { isUnauthorized() } }
        mvc.get("/v1/mood?month=dezembro") { with(asUser(gildo)) }.andExpect { status { isBadRequest() } }
        mvc.get("/v1/mood") { with(asUser(gildo)) }.andExpect { status { isBadRequest() } }
    }

    private fun goal(
        user: UUID,
        name: String,
        targetCents: Long,
        deadline: LocalDate?,
        createdDaysAgo: Long,
        savedCents: Long,
        archived: Boolean = false,
        sharedAccountId: UUID? = null,
    ) {
        val id = UUID.randomUUID()
        val created = Instant.now().minus(createdDaysAgo, ChronoUnit.DAYS)
        jdbc.update(
            "insert into goals (id, user_id, shared_account_id, name, target_cents, deadline, archived_at, created_at, updated_at) " +
                "values (?, ?, ?, ?, ?, ?, ?, ?, ?)",
            id, user, sharedAccountId, name, targetCents, deadline,
            if (archived) java.sql.Timestamp.from(created) else null,
            java.sql.Timestamp.from(created), java.sql.Timestamp.from(created),
        )
        if (savedCents > 0) {
            jdbc.update(
                "insert into goal_contributions (id, goal_id, registered_by, amount_cents, contribution_date, created_at) values (?, ?, ?, ?, ?, ?)",
                UUID.randomUUID(), id, user, savedCents, LocalDate.now(UserTimeZone.zone), java.sql.Timestamp.from(created),
            )
        }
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

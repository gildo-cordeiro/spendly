package app.spendly.api.planning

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
import org.springframework.test.web.servlet.delete
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class PlanningTest(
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
        jdbc.update("delete from goal_contributions")
        jdbc.update("delete from goals")
        jdbc.update("delete from monthly_plans")
        jdbc.update("delete from incomes")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
    }

    @Test
    fun `exemplo da spec com renda de 5000 reais`() {
        create(gildo, "Moradia", "Aluguel", 200000, "2026-12-05")
        create(gildo, "Alimentação", "Mercado", 100000, "2026-12-06")
        create(gildo, "Lazer", "Cinema", 130000, "2026-12-10")
        create(gildo, "Investimentos", "CDB", 20000, "2026-12-11")
        create(gildo, "Outros", "Diversos", 7000, "2026-12-12")

        setPlan(gildo, "2026-12", 500000, """{}""").andExpect {
            status { isOk() }
            jsonPath("$.incomeCents") { value(500000) }
            jsonPath("$.spendingCeilingCents") { value(400000) }
            jsonPath("$.groups[*].budgetGroup") { value(contains("NEEDS", "WANTS", "SAVINGS")) }
            jsonPath("$.groups[*].basisPoints") { value(contains(5000, 3000, 2000)) }
            jsonPath("$.groups[*].plannedCents") { value(contains(250000, 150000, 100000)) }
            jsonPath("$.groups[*].usedCents") { value(contains(300000, 130000, 20000)) }
            jsonPath("$.groups[*].remainingCents") { value(contains(-50000, 20000, 80000)) }
            jsonPath("$.groups[*].usedBasisPoints") { value(contains(12000, 8666, 2000)) }
            jsonPath("$.groups[*].status") { value(contains("EXCEEDED", "NEAR_LIMIT", "ON_TRACK")) }
            jsonPath("$.unclassifiedCents") { value(7000) }
        }
    }

    @Test
    fun `percentuais personalizados e resto da divisao nas necessidades`() {
        setPlan(gildo, "2026-12", 100001, """{"needsBasisPoints": 6000, "wantsBasisPoints": 2500, "savingsBasisPoints": 1500}""")
            .andExpect {
                jsonPath("$.groups[*].plannedCents") { value(contains(60001, 25000, 15000)) }
            }
    }

    @Test
    fun `rejeita percentuais que nao somam cem por cento ou incompletos`() {
        listOf(
            """{"needsBasisPoints": 5000, "wantsBasisPoints": 3000, "savingsBasisPoints": 1000}""",
            """{"needsBasisPoints": 5000}""",
        ).forEach { body ->
            setPlan(gildo, "2026-12", body).andExpect {
                status { isBadRequest() }
                jsonPath("$.type") { value("urn:spendly:problem:invalid-percentages") }
            }
        }
        setPlan(gildo, "2026-12", """{"needsBasisPoints": -1, "wantsBasisPoints": 5000, "savingsBasisPoints": 5000}""")
            .andExpect { status { isBadRequest() } }
    }

    @Test
    fun `sem receitas no mes nada e planejado e o padrao e 50-30-20`() {
        create(gildo, "Moradia", "Aluguel", 200000, "2026-12-05")
        mvc.get("/v1/plans/2026-12") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.incomeCents") { value(0) }
            jsonPath("$.groups[*].basisPoints") { value(contains(5000, 3000, 2000)) }
            jsonPath("$.groups[*].plannedCents") { value(contains(0, 0, 0)) }
            jsonPath("$.groups[*].status") { value(contains("ON_TRACK", "ON_TRACK", "ON_TRACK")) }
        }
    }

    @Test
    fun `a renda do planejamento e a soma das receitas do mes`() {
        income(gildo, "2026-12", 300000)
        income(gildo, "2026-12", 200000)
        income(gildo, "2026-11", 999900)

        mvc.get("/v1/plans/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.incomeCents") { value(500000) }
            jsonPath("$.groups[*].plannedCents") { value(contains(250000, 150000, 100000)) }
        }
    }

    @Test
    fun `reclassificar a categoria atualiza os indicadores`() {
        create(gildo, "Lazer", "Cinema", 50000, "2026-12-10")
        setPlan(gildo, "2026-12", 500000, """{}""")
        val lazer = jdbc.queryForObject<UUID>("select id from categories where user_id = ? and name = 'Lazer'", gildo)

        mvc.put("/v1/categories/$lazer") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "Lazer", "color": "#A995E8", "icon": "sports_esports", "budgetGroup": "NEEDS"}"""
        }.andExpect { status { isOk() } }

        mvc.get("/v1/plans/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.groups[*].usedCents") { value(contains(50000, 0, 0)) }
        }
    }

    @Test
    fun `o guardado em metas conta no grupo de poupanca do mes, descontada a retirada`() {
        val goalBody = mvc.post("/v1/goals") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Viagem","targetCents":1000000}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        val goal = json.readTree(goalBody)["goal"]["id"].asString()
        for ((path, amount, date) in listOf(
            Triple("contributions", 30000, "2026-12-10"),
            Triple("withdrawals", 5000, "2026-12-12"),
            Triple("contributions", 99000, "2027-01-03"),
        )) {
            mvc.post("/v1/goals/$goal/$path") {
                with(asUser(gildo))
                contentType = MediaType.APPLICATION_JSON
                content = """{"amountCents":$amount,"date":"$date"}"""
            }.andExpect { status { is2xxSuccessful() } }
        }

        setPlan(gildo, "2026-12", 500000, """{}""").andExpect {
            jsonPath("$.groups[2].budgetGroup") { value("SAVINGS") }
            jsonPath("$.groups[2].usedCents") { value(25000) }
        }
    }

    @Test
    fun `so conta parcelas do mes de referencia`() {
        create(gildo, "Moradia", "Geladeira", 120000, "2026-11-10", installmentCount = 4)
        setPlan(gildo, "2026-12", 500000, """{}""").andExpect {
            jsonPath("$.groups[0].usedCents") { value(30000) }
        }
        setPlan(gildo, "2027-02", 500000, """{}""").andExpect {
            jsonPath("$.groups[0].usedCents") { value(30000) }
        }
        setPlan(gildo, "2027-03", 500000, """{}""").andExpect {
            jsonPath("$.groups[0].usedCents") { value(0) }
        }
    }

    @Test
    fun `cada mes guarda a propria configuracao`() {
        setPlan(gildo, "2026-11", 400000, """{}""")
        setPlan(gildo, "2026-12", 600000, """{"needsBasisPoints": 6000, "wantsBasisPoints": 2000, "savingsBasisPoints": 2000}""")

        mvc.get("/v1/plans/2026-11") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.incomeCents") { value(400000) }
            jsonPath("$.groups[*].basisPoints") { value(contains(5000, 3000, 2000)) }
        }
    }

    @Test
    fun `repete o planejamento anterior, volta ao padrao e isola por usuario`() {
        setPlan(gildo, "2026-10", 400000, """{"needsBasisPoints": 6000, "wantsBasisPoints": 2000, "savingsBasisPoints": 2000}""")
        setPlan(other, "2026-11", 999900, """{"needsBasisPoints": 7000, "wantsBasisPoints": 2000, "savingsBasisPoints": 1000}""")
        income(gildo, "2026-12", 500000)

        mvc.post("/v1/plans/2026-12/repeat-previous") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.incomeCents") { value(500000) }
            jsonPath("$.groups[*].basisPoints") { value(contains(6000, 2000, 2000)) }
        }
        mvc.post("/v1/plans/2026-09/repeat-previous") { with(asUser(gildo)) }.andExpect {
            status { isConflict() }
            jsonPath("$.type") { value("urn:spendly:problem:no-previous-plan") }
        }
        mvc.delete("/v1/plans/2026-12") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }
        mvc.delete("/v1/plans/2026-12") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
        mvc.get("/v1/plans/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.groups[*].basisPoints") { value(contains(5000, 3000, 2000)) }
        }
        mvc.get("/v1/plans/2026-11") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.incomeCents") { value(0) }
            jsonPath("$.groups[*].basisPoints") { value(contains(5000, 3000, 2000)) }
        }
    }

    @Test
    fun `exige autenticacao`() {
        mvc.get("/v1/plans/2026-12").andExpect { status { isUnauthorized() } }
    }

    private fun setPlan(user: UUID, month: String, incomeCents: Long, body: String): ResultActionsDsl {
        income(user, month, incomeCents)
        return setPlan(user, month, body)
    }

    private fun income(user: UUID, month: String, amountCents: Long) {
        mvc.post("/v1/incomes") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"Salário","amountCents":$amountCents,"date":"$month-05"}"""
        }.andExpect { status { isCreated() } }
    }

    private fun setPlan(user: UUID, month: String, body: String): ResultActionsDsl =
        mvc.put("/v1/plans/$month") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body
        }

    private fun create(
        user: UUID,
        category: String,
        description: String,
        amountCents: Long,
        date: String,
        installmentCount: Int = 1,
    ) {
        val categoryId = jdbc.queryForObject<UUID>(
            "select id from categories where user_id = ? and name = ?",
            user,
            category,
        )
        mvc.post("/v1/expenses") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"$description","amountCents":$amountCents,"categoryId":"$categoryId",
                 "paymentMethod":"CREDIT","date":"$date","installmentCount":$installmentCount}
            """
        }.andExpect { status { isCreated() } }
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

package app.spendly.api.history

import app.spendly.api.TestcontainersConfig
import java.util.UUID
import org.hamcrest.Matchers.contains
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
class HistoryTest(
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
        jdbc.update("delete from incomes")
        jdbc.update("delete from monthly_plans")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
    }

    @Test
    fun `serie mensal traz todos os meses do intervalo, inclusive os vazios`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-10-05")
        create(gildo, "Lazer", "Cinema", 5000, "2026-12-20")
        create(gildo, "Compras pessoais", "Celular", 60000, "2026-11-10", installmentCount = 6)
        create(other, "Moradia", "Da outra", 77777, "2026-10-05")

        series(gildo, "2026-09", "2026-12").andExpect {
            status { isOk() }
            jsonPath("$[*].month") { value(contains("2026-09", "2026-10", "2026-11", "2026-12")) }
            jsonPath("$[*].expensesCents") { value(contains(0, 150000, 10000, 15000)) }
            jsonPath("$[*].incomeCents") { value(contains(0, 0, 0, 0)) }
            jsonPath("$[*].balanceCents") { value(contains(0, -150000, -10000, -15000)) }
        }
    }

    @Test
    fun `com receitas ligadas traz receita e saldo por mes de referencia`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-11-05")
        createIncome(gildo, 500000, "2026-11-29", "2026-12")
        createIncome(gildo, 100000, "2026-11-10", "2026-11")

        series(gildo, "2026-11", "2026-12").andExpect {
            jsonPath("$[*].incomeCents") { value(contains(100000, 500000)) }
            jsonPath("$[*].balanceCents") { value(contains(-50000, 500000)) }
        }
    }

    @Test
    fun `saldo desconta o guardado nas metas e devolve o movimento delas`() {
        createIncome(gildo, 500000, "2026-11-10", "2026-11")
        val goal = createGoal(gildo)
        goalPost("/v1/goals/$goal/contributions", gildo, """{"amountCents":120000,"date":"2026-11-12"}""")
        goalPost("/v1/goals/$goal/withdrawals", gildo, """{"amountCents":50000,"date":"2026-12-03"}""")

        series(gildo, "2026-11", "2026-12").andExpect {
            jsonPath("$[*].goalTransfersCents") { value(contains(120000, -50000)) }
            jsonPath("$[*].balanceCents") { value(contains(380000, 50000)) }
        }
    }

    @Test
    fun `meses passados nao mudam ao editar a configuracao de outro mes`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-11-05")
        mvc.post("/v1/incomes") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"Salário","amountCents":400000,"date":"2026-11-05"}"""
        }
        mvc.put("/v1/plans/2026-12") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"needsBasisPoints": 7000, "wantsBasisPoints": 2000, "savingsBasisPoints": 1000}"""
        }

        mvc.get("/v1/plans/2026-11") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.incomeCents") { value(400000) }
            jsonPath("$.groups[0].plannedCents") { value(200000) }
        }
        series(gildo, "2026-11", "2026-11").andExpect { jsonPath("$[0].expensesCents") { value(150000) } }
    }

    @Test
    fun `rejeita intervalo invertido ou maior que 24 meses`() {
        series(gildo, "2026-12", "2026-11").andExpect {
            status { isBadRequest() }
            jsonPath("$.type") { value("urn:spendly:problem:invalid-period") }
        }
        series(gildo, "2024-12", "2026-12").andExpect { status { isBadRequest() } }
        series(gildo, "2025-01", "2026-12").andExpect { status { isOk() } }
    }

    @Test
    fun `distribuicao por forma de pagamento e por categoria soma cem por cento`() {
        create(gildo, "Moradia", "A", 1000, "2026-12-01", paymentMethod = "PIX")
        create(gildo, "Lazer", "B", 1000, "2026-12-01", paymentMethod = "CREDIT")
        create(gildo, "Viagens", "C", 1000, "2026-12-01", paymentMethod = "CREDIT")
        create(gildo, "Lazer", "Fora do mês", 9999, "2026-11-01")

        mvc.get("/v1/history/months/2026-12/distribution") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.totalCents") { value(3000) }
            jsonPath("$.byPaymentMethod[*].paymentMethod") { value(contains("CREDIT", "DEBIT", "PIX", "CASH", "OTHER")) }
            jsonPath("$.byPaymentMethod[*].totalCents") { value(contains(2000, 0, 1000, 0, 0)) }
            jsonPath("$.byPaymentMethod[*].shareBasisPoints") { value(contains(6667, 0, 3333, 0, 0)) }
            jsonPath("$.byCategory[*].shareBasisPoints") { value(contains(3334, 3333, 3333)) }
        }
    }

    @Test
    fun `distribuicao exige autenticacao`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-12-05")
        create(gildo, "Lazer", "Cinema", 5000, "2026-12-20", paymentMethod = "DEBIT")

        mvc.get("/v1/history/months/2026-12/distribution") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.totalCents") { value(155000) }
            jsonPath("$.byPaymentMethod[1].totalCents") { value(5000) }
        }
        mvc.get("/v1/history/months/2026-12/distribution").andExpect { status { isUnauthorized() } }
        mvc.get("/v1/history/months?from=2026-01&to=2026-02").andExpect { status { isUnauthorized() } }
    }

    private fun createGoal(user: UUID): String {
        val body = mvc.post("/v1/goals?profile=PERSONAL") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Viagem","targetCents":1000000,"deadline":null}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return json.readTree(body)["goal"]["id"].asString()
    }

    private fun goalPost(path: String, user: UUID, body: String) {
        mvc.post("$path?profile=PERSONAL") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body
        }.andExpect { status { isCreated() } }
    }

    private fun series(user: UUID, from: String, to: String): ResultActionsDsl =
        mvc.get("/v1/history/months?from=$from&to=$to") { with(asUser(user)) }

    private fun createIncome(user: UUID, amountCents: Long, date: String, referenceMonth: String) {
        mvc.post("/v1/incomes") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": "Receita", "amountCents": $amountCents, "date": "$date", "referenceMonth": "$referenceMonth"}"""
        }.andExpect { status { isCreated() } }
    }

    private fun create(
        user: UUID,
        category: String,
        description: String,
        amountCents: Long,
        date: String,
        installmentCount: Int = 1,
        paymentMethod: String = "CREDIT",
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
                 "paymentMethod":"$paymentMethod","date":"$date","installmentCount":$installmentCount}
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

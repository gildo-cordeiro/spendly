package app.spendly.api.balance

import app.spendly.api.TestcontainersConfig
import app.spendly.api.balance.service.AccountBalanceService
import app.spendly.api.balance.service.SpendableService
import app.spendly.api.config.UserTimeZone
import app.spendly.api.planning.domain.PlanDetails
import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.LocalDate
import java.time.YearMonth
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
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class SpendableTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
    @Autowired private val spendable: SpendableService,
    @Autowired private val balance: AccountBalanceService,
) {
    private val today = LocalDate.of(2026, 12, 28)
    private lateinit var gildo: UUID
    private lateinit var couple: Ownership
    private lateinit var category: UUID

    @BeforeEach
    fun setUp() {
        clean()
        gildo = register("Gildo", "gildo-saldo@example.com")
        val accountId = UUID.fromString(
            json.readTree(
                mvc.post("/v1/shared-account") {
                    with(asUser(gildo))
                    contentType = MediaType.APPLICATION_JSON
                    content = """{"name": "Casa"}"""
                }.andReturn().response.contentAsString,
            )["id"].asString(),
        )
        couple = Ownership(gildo, accountId)
        category = categoryOf("Moradia")
    }

    @AfterEach
    fun clean() {
        jdbc.update("delete from account_balances")
        jdbc.update("delete from salary_days")
        jdbc.update("delete from recurring_occurrences")
        jdbc.update("delete from recurring_incomes")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from recurring_occurrences")
        jdbc.update("delete from recurring_expenses")
        jdbc.update("delete from incomes")
        jdbc.update("delete from monthly_plans")
        jdbc.update("delete from categories")
        jdbc.update("delete from shared_account_invitations")
        jdbc.update("delete from shared_account_members")
        jdbc.update("delete from shared_accounts")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from users")
    }

    @Test
    fun `salario que ja caiu estende o periodo ate o dia antes do proximo salario`() {
        val salary = income("Salário", 367405, "2026-12-30")
        expense("Parcela do carro", 50000, "2026-12-30")
        expense("Aluguel", 110200, "2027-01-05")
        expense("Internet depois do salário de 15/01", 6000, "2027-01-20")
        balance.start(couple, 324600, setOf(salary), today = today)

        val result = spendable.compute(couple, today, savingsExpensesCents = 0).spendable!!

        val missing = PlanDetails.DEFAULT.plannedCents(367405).getValue(BudgetGroup.SAVINGS)
        assertThat(result.until).isEqualTo(LocalDate.of(2027, 1, 14))
        assertThat(result.accountBalanceCents).isEqualTo(324600)
        assertThat(result.payableCents).isEqualTo(160200)
        assertThat(result.payables.map { it.expense.description }).containsExactly("Parcela do carro", "Aluguel")
        assertThat(result.savingsMissingCents).isEqualTo(missing)
        assertThat(result.spendableCents).isEqualTo(324600 - 160200 - missing)
    }

    @Test
    fun `salario que ainda nao caiu limita o periodo ao dia antes dele`() {
        income("Salário", 367405, "2026-12-30")
        expense("Mercado", 20000, "2026-12-29")
        expense("Parcela do carro", 50000, "2026-12-30")
        balance.start(couple, 324600, emptySet(), today = today)

        val result = spendable.compute(couple, today, savingsExpensesCents = 0).spendable!!

        assertThat(result.until).isEqualTo(LocalDate.of(2026, 12, 29))
        assertThat(result.payables.map { it.expense.description }).containsExactly("Mercado")
        assertThat(result.pendingReceipts.map { it.description }).containsExactly("Salário")
    }

    @Test
    fun `pagar uma conta tira do saldo e do que vence, entao o numero nao muda`() {
        val salary = income("Salário", 367405, "2026-12-30")
        expense("Aluguel", 110200, "2027-01-05")
        balance.start(couple, 324600, setOf(salary), today = today)
        val before = spendable.compute(couple, today, 0).spendable!!.spendableCents

        jdbc.update("update expense_installments set paid_at = now()")

        val after = spendable.compute(couple, today, 0).spendable!!
        assertThat(after.accountBalanceCents).isEqualTo(324600 - 110200)
        assertThat(after.payables).isEmpty()
        assertThat(after.spendableCents).isEqualTo(before)
    }

    @Test
    fun `receita lancada depois do ponto de partida entra no saldo na data e nunca antes`() {
        balance.start(couple, 100000, emptySet(), today = today)
        income("Pix", 5000, "2026-12-29")
        income("Pix futuro", 7000, "2027-02-01")

        assertThat(spendable.compute(couple, LocalDate.of(2026, 12, 29), 0).spendable!!.accountBalanceCents).isEqualTo(105000)
        assertThat(spendable.compute(couple, today, 0).spendable!!.accountBalanceCents).isEqualTo(100000)
    }

    @Test
    fun `guardado no mes abate o que falta guardar e o que sobra nao fica negativo`() {
        income("Salário", 100000, "2026-12-10")
        balance.start(couple, 0, emptySet(), today = today)

        assertThat(spendable.compute(couple, today, 0).spendable!!.savingsMissingCents).isEqualTo(20000)
        assertThat(spendable.compute(couple, today, 5000).spendable!!.savingsMissingCents).isEqualTo(15000)
        assertThat(spendable.compute(couple, today, 30000).spendable!!.savingsMissingCents).isEqualTo(0)
    }

    @Test
    fun `resumo do mes corrente do casal pede o ponto de partida e depois traz o numero`() {
        val month = YearMonth.now(UserTimeZone.zone)
        summary(month).andExpect {
            status { isOk() }
            jsonPath("$.spendableSetupPending") { value(true) }
            jsonPath("$.spendable") { doesNotExist() }
        }
        mvc.put("/v1/account-balance?profile=COUPLE") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"balanceCents":324600}"""
        }.andExpect {
            status { isOk() }
            jsonPath("$.configured") { value(true) }
        }
        summary(month).andExpect {
            jsonPath("$.spendableSetupPending") { value(false) }
            jsonPath("$.spendable.accountBalanceCents") { value(324600) }
        }
        summary(month.minusMonths(1)).andExpect {
            jsonPath("$.spendableSetupPending") { value(false) }
            jsonPath("$.spendable") { doesNotExist() }
        }
    }

    @Test
    fun `perfil pessoal nao tem o numero`() {
        mvc.get("/v1/summaries/${YearMonth.now(UserTimeZone.zone)}") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.spendableSetupPending") { value(false) }
            jsonPath("$.spendable") { doesNotExist() }
        }
    }

    @Test
    fun `marcar receita como recebida so vale para data futura e some da lista de pendentes`() {
        val salary = income("Salário", 367405, "2099-12-30")
        mvc.post("/v1/incomes/$salary/received?profile=COUPLE") { with(asUser(gildo)) }.andExpect { status { isOk() } }
        mvc.get("/v1/account-balance?profile=COUPLE") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.configured") { value(false) }
            jsonPath("$.futureIncomes.length()") { value(0) }
        }
    }

    @Test
    fun `receita de outra pessoa nao pode ser marcada como recebida`() {
        val salary = income("Salário", 367405, "2099-12-30")
        val intrusa = register("Intrusa", "intrusa-saldo@example.com")
        mvc.post("/v1/incomes/$salary/received") { with(asUser(intrusa)) }.andExpect { status { isNotFound() } }
        mvc.put("/v1/account-balance") {
            with(asUser(intrusa))
            contentType = MediaType.APPLICATION_JSON
            content = """{"balanceCents":1,"receivedIncomeIds":["$salary"]}"""
        }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `dias de salario comecam em 15 e 30 e podem ser trocados`() {
        mvc.get("/v1/salary-days?profile=COUPLE") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.days[0]") { value(15) }; jsonPath("$.days[1]") { value(30) } }

        mvc.put("/v1/salary-days?profile=COUPLE") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"days":[10,10]}"""
        }.andExpect { status { isOk() }; jsonPath("$.days.length()") { value(1) }; jsonPath("$.days[0]") { value(10) } }

        balance.start(couple, 324600, emptySet(), today = today)
        val result = spendable.compute(couple, today, savingsExpensesCents = 0).spendable!!
        assertThat(result.until).isEqualTo(LocalDate.of(2027, 1, 9))
    }

    @Test
    fun `dias de salario invalidos sao recusados`() {
        listOf("[]", "[0]", "[32]", "[1,2,3,4,5]").forEach { days ->
            mvc.put("/v1/salary-days?profile=COUPLE") {
                with(asUser(gildo))
                contentType = MediaType.APPLICATION_JSON
                content = """{"days":$days}"""
            }.andExpect { status { isBadRequest() } }
        }
    }

    @Test
    fun `receita fixa de salario vira sugestao e diz se o dia ja esta em uso`() {
        val salary = categoryOf("Salário", "INCOME")
        mvc.post("/v1/incomes?profile=COUPLE") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"Salário Jenny","amountCents":70000,"date":"2026-12-05","categoryId":"$salary",
                "recurring":true}"""
        }.andExpect { status { isCreated() } }

        mvc.get("/v1/salary-days?profile=COUPLE") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.suggestions[0].description") { value("Salário Jenny") }
            jsonPath("$.suggestions[0].day") { value(5) }
            jsonPath("$.suggestions[0].used") { value(false) }
        }
    }

    private fun summary(month: YearMonth) =
        mvc.get("/v1/summaries/$month?profile=COUPLE") { with(asUser(gildo)) }

    private fun income(description: String, amountCents: Long, date: String): UUID {
        val body = mvc.post("/v1/incomes?profile=COUPLE") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"$description","amountCents":$amountCents,"date":"$date"}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun expense(description: String, amountCents: Long, date: String) {
        mvc.post("/v1/expenses?profile=COUPLE") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"$description","amountCents":$amountCents,"categoryId":"$category",
                "paymentMethod":"PIX","date":"$date","installmentCount":1}"""
        }.andExpect { status { isCreated() } }
    }

    private fun categoryOf(name: String, kind: String = "EXPENSE"): UUID {
        val body = mvc.get("/v1/categories?profile=COUPLE&kind=$kind") { with(asUser(gildo)) }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body).first { it["name"].asString() == name }["id"].asString())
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

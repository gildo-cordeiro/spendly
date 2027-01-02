package app.spendly.api.summary

import app.spendly.api.TestcontainersConfig
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.summary.service.ForecastPeriodKind
import app.spendly.api.summary.service.MonthlySummaryService
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.hamcrest.Matchers.contains
import org.hamcrest.Matchers.empty
import org.junit.jupiter.api.Assertions.assertEquals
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
class MonthlySummaryTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
    @Autowired private val summaries: MonthlySummaryService,
) {
    private lateinit var gildo: UUID
    private lateinit var other: UUID

    @BeforeEach
    fun setUp() {
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from incomes")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
        gildo = register("Gildo", "gildo@example.com")
        other = register("Outra", "outra@example.com")
    }

    @Test
    fun `resume o mes considerando so as parcelas que vencem nele`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-12-05")
        create(gildo, "Lazer", "Cinema", 5000, "2026-12-20")
        create(gildo, "Compras pessoais", "Celular", 60000, "2026-11-10", installmentCount = 6)
        create(gildo, "Lazer", "Novembro", 99999, "2026-11-30")
        create(other, "Moradia", "Da outra", 77777, "2026-12-05")

        summary(gildo, "2026-12").andExpect {
            status { isOk() }
            jsonPath("$.month") { value("2026-12") }
            jsonPath("$.previousMonth") { value("2026-11") }
            jsonPath("$.nextMonth") { value("2027-01") }
            jsonPath("$.totalCents") { value(165000) }
            jsonPath("$.paidCents") { value(0) }
            jsonPath("$.pendingCents") { value(165000) }
            jsonPath("$.byCategory[*].category.name") { value(contains("Moradia", "Compras pessoais", "Lazer")) }
            jsonPath("$.byCategory[*].totalCents") { value(contains(150000, 10000, 5000)) }
            jsonPath("$.byCategory[*].shareBasisPoints") { value(contains(9091, 606, 303)) }
            jsonPath("$.byBudgetGroup[*].budgetGroup") { value(contains("NEEDS", "WANTS", "SAVINGS", "UNCLASSIFIED")) }
            jsonPath("$.byBudgetGroup[*].totalCents") { value(contains(150000, 15000, 0, 0)) }
        }
    }

    @Test
    fun `participacoes somam 100 por cento mesmo com valores iguais`() {
        create(gildo, "Moradia", "A", 1000, "2026-12-01")
        create(gildo, "Lazer", "B", 1000, "2026-12-01")
        create(gildo, "Viagens", "C", 1000, "2026-12-01")

        summary(gildo, "2026-12").andExpect {
            jsonPath("$.byCategory[*].shareBasisPoints") { value(contains(3334, 3333, 3333)) }
            jsonPath("$.byBudgetGroup[*].shareBasisPoints") { value(contains(3333, 6667, 0, 0)) }
        }
    }

    @Test
    fun `nao mistura usuarios`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-12-05")
        create(gildo, "Lazer", "Cinema", 5000, "2026-12-20")
        create(other, "Lazer", "Parcelado da outra", 30000, "2026-12-01", installmentCount = 3)

        summary(gildo, "2026-12").andExpect {
            jsonPath("$.totalCents") { value(155000) }
            jsonPath("$.upcomingInstallments") { value(empty<Any>()) }
        }
    }

    @Test
    fun `parcela de compra de 31 de janeiro entra no resumo de fevereiro`() {
        create(gildo, "Compras pessoais", "Notebook", 300000, "2027-01-31", installmentCount = 3)

        summary(gildo, "2027-02").andExpect {
            jsonPath("$.totalCents") { value(100000) }
            jsonPath("$.upcomingInstallments[0].dueDate") { value("2027-03-31") }
        }
    }

    @Test
    fun `separa pago e pendente`() {
        val aluguel = create(gildo, "Moradia", "Aluguel", 150000, "2026-12-05")
        create(gildo, "Lazer", "Cinema", 5000, "2026-12-20")
        mvc.post("/v1/expenses/$aluguel/installments/1/pay") { with(asUser(gildo)) }

        summary(gildo, "2026-12").andExpect {
            jsonPath("$.paidCents") { value(150000) }
            jsonPath("$.pendingCents") { value(5000) }
        }
    }

    @Test
    fun `proximas parcelas pendentes vencem depois do mes, em ordem`() {
        val celular = create(gildo, "Compras pessoais", "Celular", 30000, "2026-11-10", installmentCount = 3)
        create(gildo, "Lazer", "Show", 20000, "2026-12-28", installmentCount = 2)
        create(gildo, "Moradia", "Aluguel de janeiro", 150000, "2027-01-05")
        mvc.post("/v1/expenses/$celular/installments/3/pay") { with(asUser(gildo)) }

        summary(gildo, "2026-12").andExpect {
            jsonPath("$.upcomingInstallments[*].description") { value(contains("Show")) }
            jsonPath("$.upcomingInstallments[0].number") { value(2) }
            jsonPath("$.upcomingInstallments[0].installmentCount") { value(2) }
            jsonPath("$.upcomingInstallments[0].amountCents") { value(10000) }
            jsonPath("$.upcomingInstallments[0].dueDate") { value("2027-01-28") }
        }
        summary(gildo, "2026-11").andExpect {
            jsonPath("$.upcomingInstallments[*].description") { value(contains("Celular", "Show", "Show")) }
            jsonPath("$.upcomingInstallments[*].number") { value(contains(2, 1, 2)) }
        }
    }

    @Test
    fun `compromissos do proximo mes somam so parcelas pendentes de compras parceladas`() {
        val celular = create(gildo, "Compras pessoais", "Celular", 30000, "2026-10-10", installmentCount = 4)
        val tv = create(gildo, "Compras pessoais", "TV", 20000, "2026-11-15", installmentCount = 2)
        create(gildo, "Moradia", "Aluguel de dezembro", 150000, "2026-12-05")
        mvc.post("/v1/expenses/$celular/installments/1/pay") { with(asUser(gildo)) }
        mvc.post("/v1/expenses/$celular/installments/2/pay") { with(asUser(gildo)) }
        mvc.post("/v1/expenses/$tv/installments/2/pay") { with(asUser(gildo)) }

        summary(gildo, "2026-11").andExpect {
            jsonPath("$.nextMonthInstallments.totalCents") { value(7500) }
            jsonPath("$.nextMonthInstallments.purchases.length()") { value(1) }
            jsonPath("$.nextMonthInstallments.purchases[0].description") { value("Celular") }
            jsonPath("$.nextMonthInstallments.purchases[0].nextNumber") { value(3) }
            jsonPath("$.nextMonthInstallments.purchases[0].paidCount") { value(2) }
            jsonPath("$.nextMonthInstallments.purchases[0].installmentCount") { value(4) }
            jsonPath("$.nextMonthInstallments.purchases[0].remainingCount") { value(1) }
        }
        summary(gildo, "2027-05").andExpect {
            jsonPath("$.nextMonthInstallments.totalCents") { value(0) }
            jsonPath("$.nextMonthInstallments.purchases") { value(empty<Any>()) }
        }
    }

    @Test
    fun `compromissos do proximo mes viram o ano e nao incluem parcelas de outro usuario`() {
        create(gildo, "Compras pessoais", "Notebook", 60000, "2026-11-20", installmentCount = 3)
        val outra = register("Outra", "outra-compromissos@spendly.test")
        create(outra, "Compras pessoais", "Sofa", 90000, "2026-11-20", installmentCount = 3)

        summary(gildo, "2026-12").andExpect {
            jsonPath("$.nextMonthInstallments.totalCents") { value(20000) }
            jsonPath("$.nextMonthInstallments.purchases.length()") { value(1) }
            jsonPath("$.nextMonthInstallments.purchases[0].dueDate") { value("2027-01-20") }
            jsonPath("$.nextMonthInstallments.purchases[0].remainingCount") { value(0) }
        }
    }

    @Test
    fun `mes sem despesas e meses passados respondem resumo vazio`() {
        summary(gildo, "2020-02").andExpect {
            status { isOk() }
            jsonPath("$.totalCents") { value(0) }
            jsonPath("$.byCategory") { value(empty<Any>()) }
            jsonPath("$.byBudgetGroup[*].shareBasisPoints") { value(contains(0, 0, 0, 0)) }
            jsonPath("$.upcomingInstallments") { value(empty<Any>()) }
        }
    }

    @Test
    fun `saldo disponivel e receita do mes menos despesas do mes, podendo ficar negativo`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-12-05")
        summary(gildo, "2026-12").andExpect { jsonPath("$.availableBalanceCents") { value(-150000) } }

        mvc.post("/v1/incomes") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": "Salário", "amountCents": 400000, "date": "2026-12-05"}"""
        }.andExpect { status { isCreated() } }

        summary(gildo, "2026-12").andExpect { jsonPath("$.availableBalanceCents") { value(250000) } }
        create(gildo, "Lazer", "Viagem", 300000, "2026-12-20")
        summary(gildo, "2026-12").andExpect { jsonPath("$.availableBalanceCents") { value(-50000) } }
        summary(gildo, "2027-01").andExpect { jsonPath("$.availableBalanceCents") { value(0) } }
    }

    @Test
    fun `previsao do mes separa o que ja venceu do que ainda vence`() {
        mvc.post("/v1/incomes") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": "Salário", "amountCents": 400000, "date": "2099-03-05"}"""
        }.andExpect { status { isCreated() } }
        create(gildo, "Lazer", "Cinema", 30000, "2099-03-10")
        create(gildo, "Lazer", "Passagem", 100000, "2000-03-10")

        summary(gildo, "2099-03").andExpect {
            jsonPath("$.forecast.incomeCents") { value(400000) }
            jsonPath("$.forecast.spentCents") { value(0) }
            jsonPath("$.forecast.upcomingInstallmentsCents") { value(30000) }
            jsonPath("$.forecast.upcomingFixedCents") { value(0) }
            jsonPath("$.forecast.balanceCents") { value(370000) }
            jsonPath("$.forecast.upcoming[0].description") { value("Cinema") }
            jsonPath("$.forecast.upcoming[0].fixed") { value(false) }
            jsonPath("$.forecast.upcomingTotalCents") { value(30000) }
            jsonPath("$.forecast.dailyTotals[0].totalCents") { value(30000) }
            jsonPath("$.forecast.shares.upcomingInstallmentsBasisPoints") { value(750) }
            jsonPath("$.forecast.shares.balanceBasisPoints") { value(9250) }
        }
        summary(gildo, "2000-03").andExpect {
            jsonPath("$.forecast.spentCents") { value(100000) }
            jsonPath("$.forecast.upcoming") { value(empty<Any>()) }
            jsonPath("$.forecast.balanceCents") { value(-100000) }
            jsonPath("$.forecast.shares.spentBasisPoints") { value(5000) }
            jsonPath("$.forecast.shares.balanceBasisPoints") { value(5000) }
        }
    }

    @Test
    fun `previsao corta o que ainda vence pelo dia de salario`() {
        create(gildo, "Lazer", "Cinema", 30000, "2099-03-10")
        create(gildo, "Lazer", "Show", 50000, "2099-03-15")
        create(gildo, "Lazer", "Viagem", 20000, "2099-03-20")
        create(gildo, "Lazer", "Jantar", 10000, "2099-03-28")

        summary(gildo, "2099-03").andExpect {
            jsonPath("$.forecast.periods[*].kind") { value(contains("BEFORE_SALARY", "SALARY_DAY", "AFTER_SALARY")) }
            jsonPath("$.forecast.periods[*].totalCents") { value(contains(30000, 50000, 30000)) }
            jsonPath("$.forecast.periods[0].start") { value("2099-03-01") }
            jsonPath("$.forecast.periods[0].end") { value("2099-03-14") }
            jsonPath("$.forecast.periods[2].start") { value("2099-03-16") }
            jsonPath("$.forecast.periods[2].end") { value("2099-03-31") }
            jsonPath("$.forecast.overdueCents") { value(0) }
        }
    }

    @Test
    fun `previsao sem nada a vencer nao traz periodos`() {
        create(gildo, "Lazer", "Passagem", 100000, "2000-03-10")

        summary(gildo, "2000-03").andExpect {
            jsonPath("$.forecast.periods") { value(empty<Any>()) }
            jsonPath("$.forecast.overdueCents") { value(0) }
        }
    }

    @Test
    fun `depois do salario o que resta vira um periodo so e o vencido nao pago aparece como atrasado`() {
        create(gildo, "Lazer", "Antigo", 12000, "2099-03-05")
        create(gildo, "Lazer", "Hoje", 3000, "2099-03-17")
        create(gildo, "Lazer", "Final", 7000, "2099-03-25")
        val owner = Ownership(gildo, null)

        val forecast = summaries.summarize(owner, YearMonth.of(2099, 3), today = LocalDate.of(2099, 3, 17), withSpendable = false).forecast

        assertEquals(listOf(ForecastPeriodKind.REST_OF_MONTH), forecast.periods.map { it.kind })
        assertEquals(LocalDate.of(2099, 3, 18), forecast.periods.single().start)
        assertEquals(7000, forecast.periods.single().totalCents)
        assertEquals(12000, forecast.overdueCents)
    }

    @Test
    fun `teto de gastos e necessidades mais desejos sobre as receitas do mes, sem a poupanca`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-12-05")
        create(gildo, "Investimentos", "CDB", 20000, "2026-12-06")
        create(gildo, "Outros", "Diversos", 7000, "2026-12-07")
        summary(gildo, "2026-12").andExpect { jsonPath("$.budget") { doesNotExist() } }

        mvc.post("/v1/incomes") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": "Salário", "amountCents": 500000, "date": "2026-12-05"}"""
        }.andExpect { status { isCreated() } }

        summary(gildo, "2026-12").andExpect {
            jsonPath("$.budget.amountCents") { value(400000) }
            jsonPath("$.budget.balanceCents") { value(243000) }
            jsonPath("$.budget.usedBasisPoints") { value(3925) }
        }
    }

    @Test
    fun `mes invalido e autenticacao`() {
        summary(gildo, "2026-13").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
        }
        mvc.get("/v1/summaries/2026-12").andExpect { status { isUnauthorized() } }
    }

    private fun summary(user: UUID, month: String, query: String = ""): ResultActionsDsl =
        mvc.get("/v1/summaries/$month?${query.removePrefix("&")}") { with(asUser(user)) }

    private fun create(
        user: UUID,
        category: String,
        description: String,
        amountCents: Long,
        date: String,
        installmentCount: Int = 1,
    ): UUID {
        val categoryId = jdbc.queryForObject<UUID>(
            "select id from categories where user_id = ? and name = ?",
            user,
            category,
        )
        val body = mvc.post("/v1/expenses") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"$description","amountCents":$amountCents,"categoryId":"$categoryId",
                 "paymentMethod":"CREDIT","date":"$date","installmentCount":$installmentCount}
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

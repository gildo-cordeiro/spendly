package app.spendly.api.recurring

import app.spendly.api.TestcontainersConfig
import app.spendly.api.config.UserTimeZone
import java.time.YearMonth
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
import org.springframework.jdbc.core.queryForObject
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.delete
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class FixedExpenseTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    private val current = YearMonth.now(UserTimeZone.zone)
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
            "goal_contributions", "goals", "expense_installments", "expenses", "recurring_expenses",
            "incomes", "monthly_plans", "categories", "shared_account_invitations", "shared_account_members",
            "shared_accounts", "refresh_tokens", "auth_sessions", "email_verification_tokens", "users",
        ).forEach { jdbc.update("delete from $it") }
    }

    @Test
    fun `despesa fixa nasce marcada e gera o lancamento dos meses seguintes`() {
        val first = current.minusMonths(2)
        val id = create(gildo, "Aluguel", 150000, "${first.atDay(5)}", fixed = true)

        mvc.get("/v1/expenses/$id") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.recurring") { value(true) } }
        mvc.get("/v1/expenses?month=$first") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }

        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].expense.recurring") { value(true) }
            jsonPath("$[0].expense.amountCents") { value(150000) }
            jsonPath("$[0].installment.paid") { value(false) }
            jsonPath("$[0].installment.dueDate") { value("${current.atDay(5)}") }
        }
        mvc.get("/v1/expenses?month=${current.minusMonths(1)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        mvc.get("/v1/summaries/$current") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.totalCents") { value(150000) } }
    }

    @Test
    fun `nao repete duas vezes o mesmo mes nem apos o lancamento ser excluido`() {
        create(gildo, "Aluguel", 150000, "${current.minusMonths(1).atDay(5)}", fixed = true)
        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(1) } }
        val generated = jdbc.queryForObject<UUID>(
            "select id from expenses where expense_date = ?", current.atDay(5),
        )!!

        mvc.delete("/v1/expenses/$generated") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }

        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
    }

    @Test
    fun `despesa fixa aparece num mes futuro e desmarcar apaga so as ocorrencias futuras`() {
        val id = create(gildo, "Aluguel", 150000, "${current.atDay(5)}", fixed = true)
        val future = current.plusMonths(4)
        mvc.get("/v1/expenses?month=$future") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].installment.dueDate") { value("${future.atDay(5)}") }
        }

        update(gildo, id, "Aluguel", 150000, "${current.atDay(5)}", fixed = false)

        mvc.get("/v1/expenses?month=$future") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(1) } }
    }

    @Test
    fun `desmarcar a fixa encerra a repeticao`() {
        val id = create(gildo, "Aluguel", 150000, "${current.minusMonths(1).atDay(5)}", fixed = true)

        update(gildo, id, "Aluguel", 150000, "${current.minusMonths(1).atDay(5)}", fixed = false)

        mvc.get("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect { jsonPath("$.recurring") { value(false) } }
        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/summaries/$current") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.nextMonthRecurring.items.length()") { value(0) } }
    }

    @Test
    fun `editar uma fixa muda o valor dos meses seguintes`() {
        val id = create(gildo, "Aluguel", 150000, "${current.minusMonths(1).atDay(5)}", fixed = true)

        update(gildo, id, "Aluguel", 160000, "${current.minusMonths(1).atDay(5)}", fixed = true)

        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].expense.amountCents") { value(160000) } }
    }

    @Test
    fun `editar so esta mantem a fixa e os outros meses como estao`() {
        val id = create(gildo, "Aluguel", 150000, "${current.minusMonths(1).atDay(5)}", fixed = true)
        val following = current.plusMonths(1)
        mvc.get("/v1/expenses?month=$following") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].expense.amountCents") { value(150000) } }

        update(gildo, id, "Aluguel", 160000, "${current.minusMonths(1).atDay(5)}", fixed = true, scope = "THIS")

        mvc.get("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect { jsonPath("$.amountCents") { value(160000) } }
        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].expense.amountCents") { value(150000) } }
        mvc.get("/v1/expenses?month=$following") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].expense.amountCents") { value(150000) } }
        mvc.get("/v1/expenses?month=${current.plusMonths(3)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].expense.amountCents") { value(150000) } }
    }

    @Test
    fun `editar esta e as seguintes alcanca meses ja abertos e preserva anteriores e pagos`() {
        val first = current.minusMonths(2)
        val firstId = create(gildo, "Aluguel", 150000, "${first.atDay(5)}", fixed = true)
        val middle = current.minusMonths(1)
        val middleId = expenseIdOf(gildo, middle)
        mvc.get("/v1/expenses?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
        val paidMonth = current.plusMonths(1)
        val paidId = expenseIdOf(gildo, paidMonth)
        mvc.post("/v1/expenses/$paidId/installments/1/pay") { with(asUser(gildo)) }.andExpect { status { isOk() } }

        update(gildo, middleId, "Aluguel novo", 170000, "${middle.atDay(10)}", fixed = true, scope = "THIS_AND_FOLLOWING")

        mvc.get("/v1/expenses/$firstId") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.amountCents") { value(150000) }
            jsonPath("$.description") { value("Aluguel") }
        }
        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }.andExpect {
            jsonPath("$[0].expense.amountCents") { value(170000) }
            jsonPath("$[0].expense.description") { value("Aluguel novo") }
            jsonPath("$[0].installment.amountCents") { value(170000) }
            jsonPath("$[0].installment.dueDate") { value("${current.atDay(10)}") }
        }
        mvc.get("/v1/expenses?month=$paidMonth") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].expense.amountCents") { value(150000) } }
        mvc.get("/v1/expenses?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].expense.amountCents") { value(170000) } }
        mvc.get("/v1/expenses?month=${current.plusMonths(5)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].expense.amountCents") { value(170000) } }
    }

    @Test
    fun `alterar sem informar fixa mantem a repeticao`() {
        val id = create(gildo, "Aluguel", 150000, "${current.minusMonths(1).atDay(5)}", fixed = true)

        mvc.put("/v1/expenses/$id") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = payload(gildo, "Aluguel", 150000, "${current.minusMonths(1).atDay(5)}", installments = 1, fixed = null)
        }.andExpect { status { isOk() } }

        mvc.get("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect { jsonPath("$.recurring") { value(true) } }
        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(1) } }
    }

    @Test
    fun `mover a categoria leva os meses futuros da fixa junto`() {
        create(gildo, "Aluguel", 150000, "${current.minusMonths(1).atDay(5)}", fixed = true)
        val target = categoryId(gildo, "Compras pessoais")

        mvc.delete("/v1/categories/${categoryId(gildo, "Moradia")}?moveExpensesTo=$target") { with(asUser(gildo)) }
            .andExpect { status { isNoContent() } }

        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].expense.category.id") { value(target.toString()) } }
    }

    @Test
    fun `categoria de uma fixa encerrada nao pode ser excluida`() {
        val id = create(gildo, "Aluguel", 150000, "${current.atDay(5)}", fixed = true)
        mvc.delete("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }

        mvc.delete("/v1/categories/${categoryId(gildo, "Moradia")}") { with(asUser(gildo)) }
            .andExpect { status { isConflict() } }
    }

    @Test
    fun `fixa parcelada e rejeitada`() {
        mvc.post("/v1/expenses") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = payload(gildo, "Celular", 30000, "${current.atDay(10)}", installments = 3, fixed = true)
        }.andExpect { status { isBadRequest() } }
        mvc.get("/v1/expenses?month=$current") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
    }

    @Test
    fun `resumo preve as fixas ativas no proximo mes e respeita o dono`() {
        create(gildo, "Aluguel", 150000, "${current.atDay(31.coerceAtMost(current.lengthOfMonth()))}", fixed = true)

        mvc.get("/v1/summaries/$current") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.nextMonthRecurring.totalCents") { value(150000) }
            jsonPath("$.nextMonthRecurring.items.length()") { value(1) }
            jsonPath("$.committedCents") { value(150000) }
        }
        mvc.get("/v1/summaries/$current") { with(asUser(other)) }.andExpect {
            jsonPath("$.committedCents") { value(0) }
        }
        mvc.get("/v1/expenses?month=${current.plusMonths(1)}") { with(asUser(other)) }
            .andExpect { jsonPath("$.length()") { value(0) } }
    }

    @Test
    fun `resumo nao preve a fixa em meses anteriores ao inicio dela`() {
        create(gildo, "Aluguel", 150000, "${current.plusMonths(3).atDay(5)}", fixed = true)

        mvc.get("/v1/summaries/$current") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.nextMonthRecurring.items.length()") { value(0) }
            jsonPath("$.committedCents") { value(0) }
        }
        mvc.get("/v1/summaries/${current.plusMonths(2)}") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.nextMonthRecurring.items.length()") { value(1) }
        }
    }

    @Test
    fun `fixa com data limite nao gera meses depois dela nem entra na previsao`() {
        val limit = current.plusMonths(1)
        val id = create(gildo, "Curso", 30000, "${current.atDay(5)}", fixed = true, until = limit)

        mvc.get("/v1/expenses/$id") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.recurringUntil") { value("$limit") } }
        mvc.get("/v1/expenses?month=$limit") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        mvc.get("/v1/expenses?month=${limit.plusMonths(1)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/summaries/$limit") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.nextMonthRecurring.totalCents") { value(0) } }
    }

    @Test
    fun `limite anterior ao mes da despesa e rejeitado`() {
        mvc.post("/v1/expenses") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = payload(gildo, "Curso", 30000, "${current.atDay(5)}", 1, fixed = true, until = current.minusMonths(1))
        }.andExpect { status { isBadRequest() } }
    }

    @Test
    fun `encurtar o limite apaga as ocorrencias abertas depois dele e remover o limite volta a repetir`() {
        val id = create(gildo, "Curso", 30000, "${current.atDay(5)}", fixed = true)
        mvc.get("/v1/expenses?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }

        update(gildo, id, "Curso", 30000, "${current.atDay(5)}", fixed = true, scope = "THIS_AND_FOLLOWING", until = current.plusMonths(1))

        mvc.get("/v1/expenses?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/expenses?month=${current.plusMonths(1)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }

        update(gildo, id, "Curso", 30000, "${current.atDay(5)}", fixed = true, scope = "THIS_AND_FOLLOWING")
        mvc.get("/v1/expenses?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        mvc.get("/v1/expenses?month=${current.plusMonths(3)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
    }

    private fun expenseIdOf(user: UUID, month: YearMonth): UUID {
        val response = mvc.get("/v1/expenses?month=$month") { with(asUser(user)) }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(response)[0]["expense"]["id"].asString())
    }

    private fun categoryId(user: UUID, name: String = "Moradia"): UUID =
        jdbc.queryForObject<UUID>("select id from categories where user_id = ? and name = ?", user, name)!!

    private fun payload(user: UUID, description: String, amountCents: Long, date: String, installments: Int, fixed: Boolean?, scope: String? = null, until: YearMonth? = null): String {
        val recurringField = (if (fixed == null) "" else ",\"recurring\":$fixed") +
            (if (scope == null) "" else ",\"recurringScope\":\"$scope\"") +
            (if (until == null) "" else ",\"recurringUntil\":\"$until\"")
        return """
            {"description":"$description","amountCents":$amountCents,"categoryId":"${categoryId(user)}",
             "paymentMethod":"PIX","date":"$date","installmentCount":$installments$recurringField}
        """
    }

    private fun create(user: UUID, description: String, amountCents: Long, date: String, fixed: Boolean, until: YearMonth? = null): UUID {
        val response = mvc.post("/v1/expenses") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = payload(user, description, amountCents, date, installments = 1, fixed = fixed, until = until)
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(response)["id"].asString())
    }

    private fun update(user: UUID, id: UUID, description: String, amountCents: Long, date: String, fixed: Boolean, scope: String? = null, until: YearMonth? = null) {
        mvc.put("/v1/expenses/$id") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = payload(user, description, amountCents, date, installments = 1, fixed = fixed, scope = scope, until = until)
        }.andExpect { status { isOk() } }
    }

    private fun register(name: String, email: String): UUID {
        val response = mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(response)["id"].asString())
    }

    private fun asUser(user: UUID) = jwt().jwt { it.subject(user.toString()) }
}

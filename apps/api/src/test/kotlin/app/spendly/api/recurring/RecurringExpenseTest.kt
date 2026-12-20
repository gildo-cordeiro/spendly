package app.spendly.api.recurring

import app.spendly.api.TestcontainersConfig
import java.util.UUID
import org.hamcrest.Matchers.empty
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
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class RecurringExpenseTest(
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
            "recurring_expenses", "goal_contributions", "goals", "expense_installments", "expenses", "budgets",
            "incomes", "monthly_plans", "categories", "shared_account_invitations", "shared_account_members",
            "shared_accounts", "refresh_tokens", "auth_sessions", "email_verification_tokens", "users",
        ).forEach { jdbc.update("delete from $it") }
    }

    @Test
    fun `cria, altera, desativa e reativa uma despesa fixa`() {
        val id = create(gildo, "Aluguel", 150000, "Moradia", 5)

        mvc.put("/v1/recurring-expenses/$id") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = body("Aluguel do apê", 160000, "Moradia", 10)
        }.andExpect {
            status { isOk() }
            jsonPath("$.amountCents") { value(160000) }
            jsonPath("$.dayOfMonth") { value(10) }
        }
        mvc.post("/v1/recurring-expenses/$id/deactivate") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.active") { value(false) } }
        mvc.get("/v1/recurring-expenses") { with(asUser(gildo)) }
            .andExpect { jsonPath("$") { value(empty<Any>()) } }
        mvc.get("/v1/recurring-expenses?includeInactive=true") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        mvc.post("/v1/recurring-expenses/$id/activate") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.active") { value(true) } }
    }

    @Test
    fun `rejeita valor, dia e categoria invalidos`() {
        mvc.post("/v1/recurring-expenses") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = body("Aluguel", 0, "Moradia", 32)
        }.andExpect { status { isBadRequest() } }
        mvc.post("/v1/recurring-expenses") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"X","amountCents":100,"categoryId":"${UUID.randomUUID()}","dayOfMonth":1}"""
        }.andExpect { status { isBadRequest() } }
    }

    @Test
    fun `nao enxerga despesa fixa de outro usuario`() {
        val id = create(gildo, "Aluguel", 150000, "Moradia", 5)

        mvc.get("/v1/recurring-expenses/$id") { with(asUser(other)) }.andExpect { status { isNotFound() } }
        mvc.get("/v1/recurring-expenses") { with(asUser(other)) }.andExpect { jsonPath("$") { value(empty<Any>()) } }
    }

    @Test
    fun `resumo soma fixas ativas do proximo mes mais parcelas, sem duplicar`() {
        create(gildo, "Aluguel", 150000, "Moradia", 31)
        val inativa = create(gildo, "Academia", 9000, "Saúde", 10)
        mvc.post("/v1/recurring-expenses/$inativa/deactivate") { with(asUser(gildo)) }
        expense(gildo, "Celular", 30000, "2026-10-10", 3)

        mvc.get("/v1/summaries/2027-01") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.nextMonthRecurring.totalCents") { value(150000) }
            jsonPath("$.nextMonthRecurring.items.length()") { value(1) }
            jsonPath("$.nextMonthRecurring.items[0].dueDate") { value("2027-02-28") }
            jsonPath("$.nextMonthInstallments.totalCents") { value(0) }
            jsonPath("$.committedCents") { value(150000) }
        }
        mvc.get("/v1/summaries/2026-11") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.nextMonthInstallments.totalCents") { value(10000) }
            jsonPath("$.nextMonthRecurring.totalCents") { value(150000) }
            jsonPath("$.committedCents") { value(160000) }
        }
        mvc.get("/v1/summaries/2026-11") { with(asUser(other)) }.andExpect {
            jsonPath("$.committedCents") { value(0) }
        }
    }

    private fun categoryId(user: UUID, name: String): UUID =
        jdbc.queryForObject<UUID>("select id from categories where user_id = ? and name = ?", user, name)!!

    private fun body(description: String, amountCents: Long, category: String, day: Int) =
        """{"description":"$description","amountCents":$amountCents,"categoryId":"${categoryId(gildo, category)}","dayOfMonth":$day}"""

    private fun create(user: UUID, description: String, amountCents: Long, category: String, day: Int): UUID {
        val response = mvc.post("/v1/recurring-expenses") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"$description","amountCents":$amountCents,"categoryId":"${categoryId(user, category)}","dayOfMonth":$day}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(response)["id"].asString())
    }

    private fun expense(user: UUID, description: String, amountCents: Long, date: String, installments: Int) {
        mvc.post("/v1/expenses") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"$description","amountCents":$amountCents,"categoryId":"${categoryId(user, "Compras pessoais")}",
                 "paymentMethod":"CREDIT","date":"$date","installmentCount":$installments}
            """
        }.andExpect { status { isCreated() } }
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

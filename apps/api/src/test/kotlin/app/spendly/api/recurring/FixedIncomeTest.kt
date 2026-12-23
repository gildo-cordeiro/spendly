package app.spendly.api.recurring

import app.spendly.api.TestcontainersConfig
import app.spendly.api.config.UserTimeZone
import app.spendly.api.recurring.repository.RecurringIncomeRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.YearMonth
import java.util.UUID
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertTrue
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
class FixedIncomeTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
    @Autowired private val recurringIncomes: RecurringIncomeRepository,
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
            "incomes", "recurring_incomes", "monthly_plans", "categories", "shared_account_invitations", "shared_account_members",
            "shared_accounts", "refresh_tokens", "auth_sessions", "email_verification_tokens", "users",
        ).forEach { jdbc.update("delete from $it") }
    }

    @Test
    fun `receita fixa gera o lancamento dos meses seguintes e entra no resumo`() {
        val first = current.minusMonths(2)
        val id = create(gildo, "Salário", 500000, "${first.atDay(5)}", fixed = true)

        mvc.get("/v1/incomes/$id") { with(asUser(gildo)) }.andExpect { jsonPath("$.recurring") { value(true) } }
        mvc.get("/v1/incomes?month=$current") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].recurring") { value(true) }
            jsonPath("$[0].date") { value("${current.atDay(5)}") }
        }
        mvc.get("/v1/incomes?month=${current.minusMonths(1)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        mvc.get("/v1/incomes?month=$current") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        mvc.get("/v1/summaries/$current") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.incomeCents") { value(500000) } }
        mvc.get("/v1/incomes?month=$current") { with(asUser(other)) }
            .andExpect { jsonPath("$.length()") { value(0) } }
    }

    @Test
    fun `receita fixa aparece em qualquer mes futuro sem gerar os intermediarios`() {
        create(gildo, "Salário", 500000, "${current.atDay(5)}", fixed = true)

        mvc.get("/v1/incomes?month=${current.plusMonths(1)}") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].date") { value("${current.plusMonths(1).atDay(5)}") }
        }
        mvc.get("/v1/summaries/${current.plusMonths(3)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.incomeCents") { value(500000) } }
        mvc.get("/v1/incomes?month=${current.plusMonths(30)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        mvc.get("/v1/incomes?month=${current.plusMonths(1)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        val stored = jdbc.queryForObject<Int>("select count(*) from incomes")
        assertEquals(4, stored)
        mvc.get("/v1/incomes?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
    }

    @Test
    fun `mes futuro ja aberto deixa de pedir geracao`() {
        create(gildo, "Salário", 500000, "${current.atDay(5)}", fixed = true)
        val next = current.plusMonths(1).atDay(1)
        val owner = Ownership.personal(gildo)

        assertTrue(recurringIncomes.existsMissingOccurrence(owner, next))
        mvc.get("/v1/incomes?month=${current.plusMonths(1)}") { with(asUser(gildo)) }
        assertFalse(recurringIncomes.existsMissingOccurrence(owner, next))
    }

    @Test
    fun `desmarcar a fixa apaga as ocorrencias futuras ja abertas`() {
        val id = create(gildo, "Salário", 500000, "${current.atDay(5)}", fixed = true)
        mvc.get("/v1/incomes?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }

        update(gildo, id, "Salário", 500000, "${current.atDay(5)}", fixed = false)

        mvc.get("/v1/incomes?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/incomes?month=$current") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(1) } }
    }

    @Test
    fun `excluir a ocorrencia de um mes futuro nao a recria e o mes seguinte continua`() {
        create(gildo, "Salário", 500000, "${current.atDay(5)}", fixed = true)
        val next = current.plusMonths(1)
        mvc.get("/v1/incomes?month=$next") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(1) } }
        val generated = jdbc.queryForObject<UUID>("select id from incomes where income_date = ?", next.atDay(5))!!
        mvc.delete("/v1/incomes/$generated") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }

        mvc.get("/v1/incomes?month=$next") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/incomes?month=${next.plusMonths(1)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
    }

    @Test
    fun `desmarcar a fixa encerra a repeticao e alterar sem o campo mantem`() {
        val date = "${current.minusMonths(1).atDay(5)}"
        val id = create(gildo, "Salário", 500000, date, fixed = true)

        update(gildo, id, "Salário", 510000, date, fixed = null)
        mvc.get("/v1/incomes/$id") { with(asUser(gildo)) }.andExpect { jsonPath("$.recurring") { value(true) } }

        update(gildo, id, "Salário", 510000, date, fixed = false)
        mvc.get("/v1/incomes/$id") { with(asUser(gildo)) }.andExpect { jsonPath("$.recurring") { value(false) } }
        mvc.get("/v1/incomes?month=$current") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
    }

    @Test
    fun `excluir o lancamento gerado nao o recria`() {
        create(gildo, "Salário", 500000, "${current.minusMonths(1).atDay(5)}", fixed = true)
        mvc.get("/v1/incomes?month=$current") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(1) } }
        val generated = jdbc.queryForObject<UUID>("select id from incomes where income_date = ?", current.atDay(5))!!

        mvc.delete("/v1/incomes/$generated") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }

        mvc.get("/v1/incomes?month=$current") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
    }

    @Test
    fun `editar so esta mantem os outros meses e esta e as seguintes alcanca os abertos`() {
        val previous = current.minusMonths(1)
        create(gildo, "Salário", 500000, "${previous.atDay(5)}", fixed = true)
        val middleId = incomeIdOf(current)
        mvc.get("/v1/incomes?month=${current.plusMonths(2)}") { with(asUser(gildo)) }

        update(gildo, middleId, "Salário", 520000, "${current.atDay(5)}", fixed = true, scope = "THIS")
        mvc.get("/v1/incomes?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].amountCents") { value(500000) } }
        mvc.get("/v1/incomes?month=${current.plusMonths(4)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].amountCents") { value(500000) } }

        update(gildo, middleId, "Salário", 540000, "${current.atDay(8)}", fixed = true, scope = "THIS_AND_FOLLOWING")
        mvc.get("/v1/incomes?month=$previous") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].amountCents") { value(500000) } }
        mvc.get("/v1/incomes?month=${current.plusMonths(2)}") { with(asUser(gildo)) }.andExpect {
            jsonPath("$[0].amountCents") { value(540000) }
            jsonPath("$[0].date") { value("${current.plusMonths(2).atDay(8)}") }
        }
        mvc.get("/v1/incomes?month=${current.plusMonths(6)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].amountCents") { value(540000) } }
    }

    @Test
    fun `receita fixa com data limite nao gera meses depois dela`() {
        val limit = current.plusMonths(1)
        val id = create(gildo, "Bolsa", 100000, "${current.atDay(5)}", fixed = true, until = limit)

        mvc.get("/v1/incomes/$id") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.recurringUntil") { value("$limit") } }
        mvc.get("/v1/incomes?month=$limit") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        mvc.get("/v1/incomes?month=${limit.plusMonths(1)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(0) } }
    }

    @Test
    fun `encurtar o limite da receita apaga os meses abertos depois dele`() {
        val id = create(gildo, "Bolsa", 100000, "${current.atDay(5)}", fixed = true)
        mvc.get("/v1/incomes?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }

        update(gildo, id, "Bolsa", 100000, "${current.atDay(5)}", fixed = true, scope = "THIS_AND_FOLLOWING", until = current.plusMonths(1))

        mvc.get("/v1/incomes?month=${current.plusMonths(2)}") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(0) } }
    }

    private fun incomeIdOf(month: YearMonth): UUID {
        val response = mvc.get("/v1/incomes?month=$month") { with(asUser(gildo)) }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(response)[0]["id"].asString())
    }

    private fun body(description: String, amountCents: Long, date: String, fixed: Boolean?, scope: String? = null, until: YearMonth? = null): String {
        val recurringField = (if (fixed == null) "" else ""","recurring":$fixed""") +
            (if (scope == null) "" else ""","recurringScope":"$scope"""") +
            (if (until == null) "" else ""","recurringUntil":"$until"""")
        return """{"description":"$description","amountCents":$amountCents,"date":"$date"$recurringField}"""
    }

    private fun create(user: UUID, description: String, amountCents: Long, date: String, fixed: Boolean?, until: YearMonth? = null): UUID {
        val response = mvc.post("/v1/incomes") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body(description, amountCents, date, fixed, until = until)
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(response)["id"].asString())
    }

    private fun update(user: UUID, id: UUID, description: String, amountCents: Long, date: String, fixed: Boolean?, scope: String? = null, until: YearMonth? = null) {
        mvc.put("/v1/incomes/$id") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body(description, amountCents, date, fixed, scope, until)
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

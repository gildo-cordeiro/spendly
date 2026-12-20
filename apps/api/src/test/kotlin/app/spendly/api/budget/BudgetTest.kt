package app.spendly.api.budget

import app.spendly.api.TestcontainersConfig
import java.util.UUID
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
class BudgetTest(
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
        jdbc.update("delete from budgets")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
    }

    @Test
    fun `define, le, altera e remove o orcamento do mes`() {
        setBudget(gildo, "2026-12", 400000).andExpect {
            status { isOk() }
            jsonPath("$.month") { value("2026-12") }
            jsonPath("$.amountCents") { value(400000) }
        }
        setBudget(gildo, "2026-12", 450000)
        mvc.get("/v1/budgets/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.amountCents") { value(450000) }
        }
        mvc.delete("/v1/budgets/2026-12") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }
        mvc.get("/v1/budgets/2026-12") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
        mvc.delete("/v1/budgets/2026-12") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `orcamento e por usuario`() {
        setBudget(other, "2026-12", 999900)

        mvc.get("/v1/budgets/2026-12") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
        summary(gildo, "2026-12").andExpect { jsonPath("$.budget") { value(nullValue()) } }
    }

    @Test
    fun `repete o orcamento mais recente anterior ao mes`() {
        setBudget(gildo, "2026-10", 300000)
        setBudget(gildo, "2026-11", 350000)
        setBudget(gildo, "2027-02", 100000)

        mvc.post("/v1/budgets/2026-12/repeat-previous") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.month") { value("2026-12") }
            jsonPath("$.amountCents") { value(350000) }
        }
        setBudget(gildo, "2026-11", 360000)
        mvc.post("/v1/budgets/2026-12/repeat-previous") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.amountCents") { value(360000) }
        }
    }

    @Test
    fun `repetir sem orcamento anterior responde conflito`() {
        setBudget(gildo, "2027-02", 100000)

        mvc.post("/v1/budgets/2026-12/repeat-previous") { with(asUser(gildo)) }.andExpect {
            status { isConflict() }
            jsonPath("$.type") { value("urn:spendly:problem:no-previous-budget") }
        }
    }

    @Test
    fun `resumo traz orcamento, saldo e percentual usado`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-12-05")
        create(gildo, "Lazer", "Cinema", 5000, "2026-12-20")
        create(gildo, "Compras pessoais", "Celular", 60000, "2026-11-10", installmentCount = 6)
        setBudget(gildo, "2026-12", 400000)

        summary(gildo, "2026-12").andExpect {
            jsonPath("$.totalCents") { value(165000) }
            jsonPath("$.budget.amountCents") { value(400000) }
            jsonPath("$.budget.balanceCents") { value(235000) }
            jsonPath("$.budget.usedBasisPoints") { value(4125) }
        }
    }

    @Test
    fun `orcamento vale sobre o total do mes mesmo com filtro de scope`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-12-05")
        setBudget(gildo, "2026-12", 300000)

        summary(gildo, "2026-12", "&scope=SHARED").andExpect {
            jsonPath("$.totalCents") { value(0) }
            jsonPath("$.budget.balanceCents") { value(150000) }
            jsonPath("$.budget.usedBasisPoints") { value(5000) }
        }
    }

    @Test
    fun `resumo sem gasto mostra saldo cheio e sem orcamento nao traz bloco`() {
        setBudget(gildo, "2026-12", 400000)

        summary(gildo, "2026-12").andExpect {
            jsonPath("$.budget.balanceCents") { value(400000) }
            jsonPath("$.budget.usedBasisPoints") { value(0) }
        }
        summary(gildo, "2027-01").andExpect { jsonPath("$.budget") { value(nullValue()) } }
    }

    @Test
    fun `orcamento estourado tem saldo negativo e passa de cem por cento`() {
        create(gildo, "Moradia", "Aluguel", 150000, "2026-12-05")
        setBudget(gildo, "2026-12", 100000)

        summary(gildo, "2026-12").andExpect {
            jsonPath("$.budget.balanceCents") { value(-50000) }
            jsonPath("$.budget.usedBasisPoints") { value(15000) }
        }
    }

    @Test
    fun `exige autenticacao e rejeita valor invalido`() {
        mvc.get("/v1/budgets/2026-12").andExpect { status { isUnauthorized() } }
        listOf("""{"amountCents": 0}""", """{"amountCents": 100000000001}""", "{}").forEach { body ->
            mvc.put("/v1/budgets/2026-12") {
                with(asUser(gildo))
                contentType = MediaType.APPLICATION_JSON
                content = body
            }.andExpect { status { isBadRequest() } }
        }
        mvc.put("/v1/budgets/2026-13") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"amountCents": 1000}"""
        }.andExpect { status { isBadRequest() } }
    }

    private fun setBudget(user: UUID, month: String, amountCents: Long): ResultActionsDsl =
        mvc.put("/v1/budgets/$month") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"amountCents": $amountCents}"""
        }

    private fun summary(user: UUID, month: String, query: String = ""): ResultActionsDsl =
        mvc.get("/v1/summaries/$month?x=1$query") { with(asUser(user)) }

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
                 "paymentMethod":"CREDIT","date":"$date","installmentCount":$installmentCount,"scope":"PERSONAL"}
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

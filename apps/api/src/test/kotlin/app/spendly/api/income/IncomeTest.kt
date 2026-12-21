package app.spendly.api.income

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
class IncomeTest(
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
    fun `cria receita e assume o mes da data quando o mes de referencia nao vem`() {
        mvc.post("/v1/incomes") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": " Salário ", "amountCents": 500000, "date": "2026-12-05"}"""
        }.andExpect {
            status { isCreated() }
            jsonPath("$.description") { value("Salário") }
            jsonPath("$.amountCents") { value(500000) }
            jsonPath("$.date") { value("2026-12-05") }
            jsonPath("$.referenceMonth") { value("2026-12") }
        }
    }

    @Test
    fun `receita pode pertencer a um mes diferente da data`() {
        create(gildo, "Salário adiantado", 500000, "2026-11-29", "2026-12")

        list(gildo, "2026-12").andExpect { jsonPath("$[*].description") { value(contains("Salário adiantado")) } }
        list(gildo, "2026-11").andExpect { jsonPath("$") { isEmpty() } }
    }

    @Test
    fun `lista so as receitas do usuario no mes, da mais recente para a mais antiga`() {
        create(gildo, "Salário", 500000, "2026-12-05")
        create(gildo, "Freela", 80000, "2026-12-18")
        create(gildo, "Novembro", 1000, "2026-11-10")
        create(other, "Da outra", 99999, "2026-12-05")

        list(gildo, "2026-12").andExpect {
            status { isOk() }
            jsonPath("$[*].description") { value(contains("Freela", "Salário")) }
        }
    }

    @Test
    fun `altera e exclui a receita`() {
        val id = create(gildo, "Salário", 500000, "2026-12-05")

        mvc.put("/v1/incomes/$id") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": "Salário líquido", "amountCents": 450000, "date": "2026-12-06", "referenceMonth": "2027-01"}"""
        }.andExpect {
            status { isOk() }
            jsonPath("$.description") { value("Salário líquido") }
            jsonPath("$.amountCents") { value(450000) }
            jsonPath("$.referenceMonth") { value("2027-01") }
        }
        mvc.delete("/v1/incomes/$id") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }
        mvc.get("/v1/incomes/$id") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `nao acessa nem altera receita de outro usuario`() {
        val id = create(other, "Da outra", 99999, "2026-12-05")

        mvc.get("/v1/incomes/$id") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
        mvc.delete("/v1/incomes/$id") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `rejeita valor zerado e descricao em branco`() {
        mvc.post("/v1/incomes") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": " ", "amountCents": 0, "date": "2026-12-05"}"""
        }.andExpect { status { isBadRequest() } }
    }

    @Test
    fun `exige autenticacao`() {
        mvc.get("/v1/incomes?month=2026-12").andExpect { status { isUnauthorized() } }
        mvc.get("/v1/account/preferences").andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `nao altera receita de outro usuario`() {
        val id = create(other, "Da outra", 99999, "2026-12-05")

        mvc.put("/v1/incomes/$id") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": "x", "amountCents": 1, "date": "2026-12-05"}"""
        }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `rejeita entradas invalidas`() {
        val tooLong = "a".repeat(121)
        listOf(
            """{"description": "x", "amountCents": 100000000001, "date": "2026-12-05"}""",
            """{"description": "$tooLong", "amountCents": 100, "date": "2026-12-05"}""",
            """{"description": "x", "amountCents": 100, "date": "2026-12-05", "referenceMonth": "dezembro"}""",
        ).forEach { body ->
            mvc.post("/v1/incomes") {
                with(asUser(gildo))
                contentType = MediaType.APPLICATION_JSON
                content = body
            }.andExpect { status { isBadRequest() } }
        }
        mvc.get("/v1/incomes?month=2026-13") { with(asUser(gildo)) }.andExpect { status { isBadRequest() } }
        mvc.put("/v1/account/preferences") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = "{}"
        }.andExpect { status { isBadRequest() } }
    }

    @Test
    fun `receita de fim de ano pode valer para o ano seguinte`() {
        create(gildo, "13º", 300000, "2026-12-31", "2027-01")

        list(gildo, "2027-01").andExpect { jsonPath("$[*].description") { value(contains("13º")) } }
        list(gildo, "2026-12").andExpect { jsonPath("$") { isEmpty() } }
    }

    @Test
    fun `resumo traz as receitas do mes sem precisar ligar nada`() {
        create(gildo, "Salário", 500000, "2026-12-05")
        create(gildo, "Freela", 80000, "2026-12-18")
        create(gildo, "Outro mês", 1000, "2026-11-10")
        create(other, "Da outra", 99999, "2026-12-05")

        summary(gildo, "2026-12").andExpect {
            jsonPath("$.incomeCents") { value(580000) }
            jsonPath("$.availableBalanceCents") { value(580000) }
        }
        summary(gildo, "2027-02").andExpect {
            jsonPath("$.incomeCents") { value(0) }
            jsonPath("$.availableBalanceCents") { value(0) }
        }
    }

    @Test
    fun `receita aceita categoria de receita ativa e recusa categoria de despesa`() {
        val incomeCategory = categoryId(gildo, "INCOME", "Salário")
        val expenseCategory = categoryId(gildo, "EXPENSE", "Moradia")

        post(gildo, """{"description":"Pagamento","amountCents":100,"date":"2026-12-05","categoryId":"$incomeCategory"}""")
            .andExpect {
                status { isCreated() }
                jsonPath("$.categoryId") { value(incomeCategory.toString()) }
            }
        post(gildo, """{"description":"Errada","amountCents":100,"date":"2026-12-05","categoryId":"$expenseCategory"}""")
            .andExpect {
                status { isBadRequest() }
                jsonPath("$.code") { value("INVALID_CATEGORY") }
            }
        post(other, """{"description":"Alheia","amountCents":100,"date":"2026-12-05","categoryId":"$incomeCategory"}""")
            .andExpect { status { isBadRequest() } }
    }

    @Test
    fun `categoria de receita em uso nao pode ser excluida`() {
        val incomeCategory = categoryId(gildo, "INCOME", "Extra")
        post(gildo, """{"description":"Bico","amountCents":100,"date":"2026-12-05","categoryId":"$incomeCategory"}""")
            .andExpect { status { isCreated() } }

        mvc.delete("/v1/categories/$incomeCategory") { with(asUser(gildo)) }.andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("CATEGORY_IN_USE") }
        }
    }

    private fun post(user: UUID, body: String): ResultActionsDsl =
        mvc.post("/v1/incomes") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body
        }

    private fun categoryId(user: UUID, kind: String, name: String): UUID {
        val body = mvc.get("/v1/categories?kind=$kind") { with(asUser(user)) }.andReturn().response.contentAsString
        val node = json.readTree(body).first { it["name"].asString() == name }
        return UUID.fromString(node["id"].asString())
    }

    private fun summary(user: UUID, month: String): ResultActionsDsl =
        mvc.get("/v1/summaries/$month") { with(asUser(user)) }

    private fun list(user: UUID, month: String): ResultActionsDsl =
        mvc.get("/v1/incomes?month=$month") { with(asUser(user)) }

    private fun create(user: UUID, description: String, amountCents: Long, date: String, referenceMonth: String? = null): String {
        val reference = referenceMonth?.let { ""","referenceMonth": "$it"""" }.orEmpty()
        val body = mvc.post("/v1/incomes") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": "$description", "amountCents": $amountCents, "date": "$date"$reference}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return json.readTree(body)["id"].asString()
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

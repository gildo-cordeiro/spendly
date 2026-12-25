package app.spendly.api.settlement

import app.spendly.api.TestcontainersConfig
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
class SettlementTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    private lateinit var gildo: UUID
    private lateinit var jenny: UUID
    private lateinit var intrusa: UUID
    private lateinit var category: UUID

    @BeforeEach
    fun setUp() {
        clean()
        gildo = register("Gildo", "gildo-acerto@example.com")
        jenny = register("Jenny", "jenny-acerto@example.com")
        intrusa = register("Intrusa", "intrusa-acerto@example.com")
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
            UUID.randomUUID(), accountId, jenny,
        )
        category = categoryOf(gildo, "Moradia")
    }

    @AfterEach
    fun clean() {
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
    fun `quem pagou muda o saldo e a despesa sem pagador conta para quem registrou`() {
        expense(gildo, "Aluguel", 100000)
        expense(gildo, "Mercado", 20000, paidBy = jenny)

        settlement(jenny, "2026-12").andExpect {
            status { isOk() }
            jsonPath("$.enabled") { value(true) }
            jsonPath("$.totalCents") { value(120000) }
            jsonPath("$.owedCents") { value(40000) }
            jsonPath("$.debtor.name") { value("Jenny") }
            jsonPath("$.creditor.name") { value("Gildo") }
            jsonPath("$.members[0].paidCents") { value(100000) }
            jsonPath("$.members[0].shareCents") { value(60000) }
            jsonPath("$.members[1].paidCents") { value(20000) }
            jsonPath("$.expenses.length()") { value(2) }
        }
    }

    @Test
    fun `despesa fixa repete o pagador nos meses seguintes`() {
        mvc.post("/v1/expenses?profile=COUPLE") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = body("Internet", 6000, jenny).replace("\"installmentCount\":1", "\"installmentCount\":1,\"recurring\":true")
        }.andExpect { status { isCreated() } }

        mvc.get("/v1/expenses?month=2027-01&profile=COUPLE") { with(asUser(gildo)) }.andExpect { status { isOk() } }
        settlement(gildo, "2027-01").andExpect {
            jsonPath("$.expenses[0].description") { value("Internet") }
            jsonPath("$.expenses[0].paidBy.name") { value("Jenny") }
            jsonPath("$.creditor.name") { value("Jenny") }
        }
    }

    @Test
    fun `pagador que nao e do casal e recusado`() {
        mvc.post("/v1/expenses?profile=COUPLE") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = body("Aluguel", 100000, intrusa)
        }.andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_PAYER") }
        }
    }

    @Test
    fun `acerto registrado abate o saldo do mes e pode ser removido`() {
        expense(gildo, "Aluguel", 100000)

        payment(jenny, jenny, 30000).andExpect { status { isNoContent() } }
        settlement(gildo, "2026-12").andExpect {
            jsonPath("$.owedCents") { value(20000) }
            jsonPath("$.payments.length()") { value(1) }
            jsonPath("$.payments[0].receiver.name") { value("Gildo") }
        }
        settlement(gildo, "2027-01").andExpect { jsonPath("$.owedCents") { value(0) } }

        val id = json.readTree(settlement(gildo, "2026-12").andReturn().response.contentAsString)["payments"][0]["id"].asString()
        mvc.delete("/v1/shared-account/settlement/payments/$id") { with(asUser(intrusa)) }.andExpect { status { isNotFound() } }
        mvc.delete("/v1/shared-account/settlement/payments/$id") { with(asUser(jenny)) }.andExpect { status { isNoContent() } }
        settlement(gildo, "2026-12").andExpect { jsonPath("$.owedCents") { value(50000) } }
    }

    @Test
    fun `regra personalizada vale a partir do mes escolhido e os anteriores mantem a regra`() {
        expense(gildo, "Aluguel", 100000)
        expense(gildo, "Aluguel", 100000, date = "2027-01-10")

        configure(jenny, """{"enabled":true,"split":{"mode":"CUSTOM","customUserId":"$gildo","customBasisPoints":7000,"effectiveFrom":"2027-01"}}""")
            .andExpect { status { isNoContent() } }

        settlement(gildo, "2026-12").andExpect {
            jsonPath("$.rule.mode") { value("EQUAL") }
            jsonPath("$.owedCents") { value(50000) }
        }
        settlement(gildo, "2027-01").andExpect {
            jsonPath("$.rule.mode") { value("CUSTOM") }
            jsonPath("$.rule.effectiveFrom") { value("2027-01") }
            jsonPath("$.owedCents") { value(30000) }
        }
    }

    @Test
    fun `divisao proporcional a renda usa as receitas do casal no mes`() {
        expense(gildo, "Aluguel", 100000)
        income(gildo, 600000)
        income(jenny, 400000)

        configure(gildo, """{"enabled":true,"split":{"mode":"INCOME","effectiveFrom":"2026-12"}}""").andExpect { status { isNoContent() } }

        settlement(jenny, "2026-12").andExpect {
            jsonPath("$.members[0].shareBasisPoints") { value(6000) }
            jsonPath("$.members[1].shareCents") { value(40000) }
            jsonPath("$.owedCents") { value(40000) }
        }
    }

    @Test
    fun `desligado devolve o acerto vazio e religar traz tudo de volta`() {
        expense(gildo, "Aluguel", 100000)
        configure(gildo, """{"enabled":false}""").andExpect { status { isNoContent() } }
        settlement(jenny, "2026-12").andExpect {
            jsonPath("$.enabled") { value(false) }
            jsonPath("$.members.length()") { value(0) }
            jsonPath("$.expenses.length()") { value(0) }
        }
        configure(gildo, """{"enabled":true}""").andExpect { status { isNoContent() } }
        settlement(jenny, "2026-12").andExpect { jsonPath("$.owedCents") { value(50000) } }
    }

    @Test
    fun `regra personalizada exige integrante e porcentagem valida, e quem nao e do casal nao acessa`() {
        configure(gildo, """{"enabled":true,"split":{"mode":"CUSTOM","customUserId":"$intrusa","customBasisPoints":5000,"effectiveFrom":"2026-12"}}""")
            .andExpect { status { isBadRequest() } }
        configure(gildo, """{"enabled":true,"split":{"mode":"CUSTOM","customUserId":"$gildo","customBasisPoints":10000,"effectiveFrom":"2026-12"}}""")
            .andExpect { status { isBadRequest() } }
        settlement(intrusa, "2026-12").andExpect { status { isNotFound() } }
    }

    private fun settlement(user: UUID, month: String) =
        mvc.get("/v1/shared-account/settlement?month=$month") { with(asUser(user)) }

    private fun configure(user: UUID, content: String) =
        mvc.put("/v1/shared-account/settlement/settings") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            this.content = content
        }

    private fun payment(user: UUID, payer: UUID, amountCents: Long) =
        mvc.post("/v1/shared-account/settlement/payments") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"payerId":"$payer","amountCents":$amountCents,"month":"2026-12","settledOn":"2026-12-26"}"""
        }

    private fun income(user: UUID, amountCents: Long) =
        mvc.post("/v1/incomes?profile=COUPLE") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"Salário","amountCents":$amountCents,"date":"2026-12-05"}"""
        }.andExpect { status { isCreated() } }

    private fun body(description: String, amountCents: Long, paidBy: UUID?, date: String = "2026-12-10") = """
        {"description":"$description","amountCents":$amountCents,"categoryId":"$category",
         "paymentMethod":"PIX","date":"$date","installmentCount":1${paidBy?.let { ""","paidBy":"$it"""" }.orEmpty()}}
    """

    private fun expense(user: UUID, description: String, amountCents: Long, paidBy: UUID? = null, date: String = "2026-12-10") =
        mvc.post("/v1/expenses?profile=COUPLE") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body(description, amountCents, paidBy, date)
        }.andExpect { status { isCreated() } }

    private fun categoryOf(user: UUID, name: String): UUID {
        val body = mvc.get("/v1/categories?profile=COUPLE") { with(asUser(user)) }.andReturn().response.contentAsString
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

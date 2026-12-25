package app.spendly.api.installment

import app.spendly.api.TestcontainersConfig
import java.util.UUID
import org.hamcrest.Matchers.contains
import org.hamcrest.Matchers.empty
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
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class InstallmentScheduleTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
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
        jdbc.update("delete from cards")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
        gildo = register("Gildo", "gildo@example.com")
        other = register("Outra", "outra@example.com")
    }

    @Test
    fun `agenda mostra quanto vence por mes e quando cada compra acaba`() {
        val celular = create(gildo, "Compras pessoais", "Celular", 30000, "2026-10-10", installmentCount = 4)
        val tv = create(gildo, "Compras pessoais", "TV", 20000, "2026-11-15", installmentCount = 2)
        create(gildo, "Compras pessoais", "Notebook", 60000, "2026-12-20", installmentCount = 3)
        create(gildo, "Moradia", "Aluguel", 150000, "2026-12-05")
        create(other, "Compras pessoais", "Sofa", 90000, "2026-12-20", installmentCount = 3)
        pay(celular, 1)
        pay(celular, 2)
        pay(tv, 1)
        pay(tv, 2)

        schedule(gildo, "from=2026-12").andExpect {
            status { isOk() }
            jsonPath("$.from") { value("2026-12") }
            jsonPath("$.months[*].month") { value(contains("2026-12", "2027-01", "2027-02")) }
            jsonPath("$.months[*].totalCents") { value(contains(37500, 27500, 20000)) }
            jsonPath("$.months[*].pendingCents") { value(contains(27500, 27500, 20000)) }
            jsonPath("$.months[*].endingCents") { value(contains(10000, 7500, 20000)) }
            jsonPath("$.months[1].items[*].description") { value(contains("Notebook", "Celular")) }
            jsonPath("$.months[1].items[1].last") { value(true) }
            jsonPath("$.purchases[*].description") { value(contains("Celular", "Notebook")) }
            jsonPath("$.purchases[0].nextNumber") { value(3) }
            jsonPath("$.purchases[0].paidCount") { value(2) }
            jsonPath("$.purchases[0].remainingCents") { value(15000) }
            jsonPath("$.purchases[0].lastDueDate") { value("2027-01-10") }
            jsonPath("$.purchases[1].remainingCents") { value(60000) }
            jsonPath("$.purchases[1].installmentCents") { value(20000) }
        }
    }

    @Test
    fun `agenda separa os totais por cartao e agrupa compras sem cartao`() {
        val nubank = createCard(gildo, "Nubank")
        val uni = createCard(gildo, "Uniclass")
        create(gildo, "Compras pessoais", "Salao", 40000, "2026-11-05", installmentCount = 2, cardId = nubank)
        create(gildo, "Compras pessoais", "Sapato", 30000, "2026-12-05", installmentCount = 3, cardId = uni)
        create(gildo, "Compras pessoais", "Cadeira", 20000, "2026-12-12", installmentCount = 2)

        schedule(gildo, "from=2026-12&months=5").andExpect {
            jsonPath("$.months[4].byCard") { value(empty<Any>()) }
            jsonPath("$.months[4].endingCount") { value(0) }
            jsonPath("$.cards[*].name") { value(contains("Nubank", "Uniclass")) }
            jsonPath("$.months[0].totalCents") { value(40000) }
            jsonPath("$.months[0].byCard.length()") { value(3) }
            jsonPath("$.months[0].byCard[0].cardId") { value(nubank.toString()) }
            jsonPath("$.months[0].byCard[0].totalCents") { value(20000) }
            jsonPath("$.months[0].byCard[0].endingCents") { value(20000) }
            jsonPath("$.months[0].byCard[0].endingCount") { value(1) }
            jsonPath("$.months[0].byCard[1].cardId") { value(uni.toString()) }
            jsonPath("$.months[0].byCard[2].cardId") { value(null) }
            jsonPath("$.months[0].endingCount") { value(1) }
            jsonPath("$.months[0].items[?(@.description == 'Salao')].cardId") { value(contains(nubank.toString())) }
            jsonPath("$.purchases.length()") { value(3) }
        }
    }

    @Test
    fun `periodo limitado inclui meses sem parcelas e nao esconde compras que acabam depois`() {
        create(gildo, "Compras pessoais", "Notebook", 60000, "2026-12-20", installmentCount = 3)

        schedule(gildo, "from=2026-11&months=2").andExpect {
            jsonPath("$.months.length()") { value(2) }
            jsonPath("$.months[0].totalCents") { value(0) }
            jsonPath("$.months[0].items") { value(empty<Any>()) }
            jsonPath("$.months[1].totalCents") { value(20000) }
            jsonPath("$.purchases.length()") { value(1) }
        }
    }

    @Test
    fun `parcela paga no mes inicial continua no total do mes e compra quitada antes some`() {
        val tv = create(gildo, "Compras pessoais", "TV", 20000, "2026-11-15", installmentCount = 2)
        val radio = create(gildo, "Compras pessoais", "Radio", 10000, "2026-10-15", installmentCount = 2)
        pay(tv, 1)
        pay(tv, 2)
        pay(radio, 1)
        pay(radio, 2)

        schedule(gildo, "from=2026-12").andExpect {
            jsonPath("$.months[0].totalCents") { value(10000) }
            jsonPath("$.months[0].pendingCents") { value(0) }
            jsonPath("$.months[0].endingCents") { value(10000) }
            jsonPath("$.purchases") { value(empty<Any>()) }
        }
    }

    @Test
    fun `sem months a agenda para em 60 meses mesmo com mes inicial muito antigo`() {
        schedule(gildo, "from=1900-01").andExpect {
            status { isOk() }
            jsonPath("$.months.length()") { value(1) }
        }
        create(gildo, "Compras pessoais", "Notebook", 60000, "2026-12-20", installmentCount = 3)
        schedule(gildo, "from=2026-12").andExpect { jsonPath("$.months.length()") { value(3) } }
    }

    @Test
    fun `parcela pendente anterior ao mes inicial nao entra no falta pagar`() {
        create(gildo, "Compras pessoais", "Notebook", 60000, "2026-10-20", installmentCount = 4)

        schedule(gildo, "from=2026-12").andExpect {
            jsonPath("$.purchases[0].nextNumber") { value(3) }
            jsonPath("$.purchases[0].remainingCents") { value(30000) }
        }
    }

    @Test
    fun `sem compras parceladas a agenda vem vazia`() {
        schedule(gildo, "from=2026-12").andExpect {
            status { isOk() }
            jsonPath("$.months.length()") { value(1) }
            jsonPath("$.months[0].totalCents") { value(0) }
            jsonPath("$.purchases") { value(empty<Any>()) }
        }
    }

    @Test
    fun `quantidade de meses invalida e autenticacao`() {
        schedule(gildo, "months=0").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_SCHEDULE_MONTHS") }
        }
        schedule(gildo, "months=61").andExpect { status { isBadRequest() } }
        mvc.get("/v1/installments/schedule").andExpect { status { isUnauthorized() } }
    }

    private fun schedule(user: UUID, query: String): ResultActionsDsl =
        mvc.get("/v1/installments/schedule?$query") { with(asUser(user)) }

    private fun pay(expense: UUID, number: Int) {
        mvc.post("/v1/expenses/$expense/installments/$number/pay") { with(asUser(gildo)) }
            .andExpect { status { is2xxSuccessful() } }
    }

    private fun create(
        user: UUID,
        category: String,
        description: String,
        amountCents: Long,
        date: String,
        installmentCount: Int = 1,
        cardId: UUID? = null,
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
                 "paymentMethod":"CREDIT","date":"$date","installmentCount":$installmentCount${cardId?.let { ""","cardId":"$it"""" }.orEmpty()}}
            """
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun createCard(user: UUID, name: String): UUID {
        val body = mvc.post("/v1/cards") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"$name","brand":"MASTERCARD","lastDigits":"1234","color":"#5275D8","closingDay":9,"dueDay":15}"""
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

package app.spendly.api.card

import app.spendly.api.TestcontainersConfig
import app.spendly.api.card.service.CardInvoiceService
import app.spendly.api.config.UserTimeZone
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
import org.hamcrest.Matchers.contains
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
class CardTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
    @Autowired private val invoices: CardInvoiceService,
) {
    private lateinit var gildo: UUID
    private lateinit var other: UUID

    @BeforeEach
    fun setUp() {
        cleanUp()
        gildo = register("Gildo", "gildo@example.com")
        other = register("Outra", "outra@example.com")
    }

    @AfterEach
    fun cleanUp() {
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from recurring_expenses")
        jdbc.update("delete from cards")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
    }

    @Test
    fun `cadastra, lista, altera e arquiva um cartao`() {
        val id = createCard(gildo, card("Nubank")).andExpect {
            status { isCreated() }
            jsonPath("$.name") { value("Nubank") }
            jsonPath("$.closingDay") { value(25) }
            jsonPath("$.archived") { value(false) }
        }.id()

        mvc.put("/v1/cards/$id") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = card("Nubank Roxo", closingDay = 10, dueDay = 17)
        }.andExpect {
            status { isOk() }
            jsonPath("$.name") { value("Nubank Roxo") }
            jsonPath("$.dueDay") { value(17) }
        }

        mvc.post("/v1/cards/$id/archive") { with(asUser(gildo)) }.andExpect { jsonPath("$.archived") { value(true) } }
        mvc.get("/v1/cards") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/cards?includeArchived=true") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        mvc.post("/v1/cards/$id/unarchive") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.archived") { value(false) } }
    }

    @Test
    fun `rejeita nome repetido, dia invalido e final com formato errado`() {
        createCard(gildo, card("Nubank")).andExpect { status { isCreated() } }
        createCard(gildo, card("nubank")).andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("CARD_NAME_TAKEN") }
        }
        createCard(gildo, card("Outro", closingDay = 32)).andExpect { status { isBadRequest() } }
        createCard(gildo, card("Outro", lastDigits = "12a4")).andExpect { status { isBadRequest() } }
        createCard(other, card("Nubank")).andExpect { status { isCreated() } }
    }

    @Test
    fun `cartao de outro usuario nao e visivel`() {
        val id = createCard(gildo, card("Nubank")).id()
        mvc.get("/v1/cards/$id") { with(asUser(other)) }.andExpect { status { isNotFound() } }
        mvc.get("/v1/cards") { with(asUser(other)) }.andExpect { jsonPath("$.length()") { value(0) } }
    }

    @Test
    fun `compra em andamento no cartao conta a fatura a partir da parcela atual`() {
        val cardId = createCard(gildo, card("Nubank", closingDay = 25, dueDay = 5)).id()
        mvc.post("/v1/expenses") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = expenseBody(cardId, date = "2026-12-26", installmentCount = 6, firstInstallmentNumber = 5)
        }.andExpect {
            status { isCreated() }
            jsonPath("$.installments[*].number") { value(contains(5, 6)) }
            jsonPath("$.installments[0].dueDate") { value("2027-02-05") }
            jsonPath("$.installments[1].dueDate") { value("2027-03-05") }
        }
    }

    @Test
    fun `parcelas da compra no cartao caem nos vencimentos da fatura`() {
        val cardId = createCard(gildo, card("Nubank", closingDay = 25, dueDay = 5)).id()
        createExpense(gildo, cardId, date = "2026-12-26", installmentCount = 3).andExpect {
            status { isCreated() }
            jsonPath("$.card.id") { value(cardId.toString()) }
            jsonPath("$.installments[0].dueDate") { value("2027-02-05") }
            jsonPath("$.installments[1].dueDate") { value("2027-03-05") }
            jsonPath("$.installments[2].dueDate") { value("2027-04-05") }
        }
    }

    @Test
    fun `trocar o cartao refaz as parcelas e cartao so vale no credito`() {
        val cardId = createCard(gildo, card("Nubank", closingDay = 25, dueDay = 30)).id()
        val expenseId = createExpense(gildo, null, date = "2026-12-10", installmentCount = 2).id()
        mvc.put("/v1/expenses/$expenseId") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = expenseBody(cardId, date = "2026-12-10", installmentCount = 2)
        }.andExpect {
            status { isOk() }
            jsonPath("$.installments[0].dueDate") { value("2026-12-30") }
            jsonPath("$.installments[1].dueDate") { value("2027-01-30") }
        }
        createExpense(gildo, cardId, paymentMethod = "PIX").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_CARD") }
        }
    }

    @Test
    fun `cartao arquivado ou de outro usuario e recusado na despesa`() {
        val cardId = createCard(gildo, card("Nubank")).id()
        createExpense(other, cardId).andExpect { status { isBadRequest() } }
        mvc.post("/v1/cards/$cardId/archive") { with(asUser(gildo)) }
        createExpense(gildo, cardId).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_CARD") }
        }
    }

    @Test
    fun `fixa no cartao gera cada mes na fatura certa e arquivar depois nao impede editar a despesa`() {
        val cardId = createCard(gildo, card("Nubank", closingDay = 25, dueDay = 5)).id()
        val current = YearMonth.now(UserTimeZone.zone)
        val next = current.plusMonths(1)
        mvc.post("/v1/expenses") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = expenseBody(cardId, date = "${current.atDay(10)}")
                .replace("\"installmentCount\":1", "\"installmentCount\":1,\"recurring\":true")
        }.andExpect {
            status { isCreated() }
            jsonPath("$.recurring") { value(true) }
            jsonPath("$.card.id") { value(cardId.toString()) }
            jsonPath("$.installments[0].dueDate") { value("${next.atDay(5)}") }
        }
        mvc.get("/v1/expenses?month=$next") { with(asUser(gildo)) }.andExpect { status { isOk() } }
        val dueDates = jdbc.queryForList(
            "select i.due_date from expense_installments i join expenses e on e.id = i.expense_id " +
                "where e.card_id = ? and e.expense_date = ?",
            cardId,
            next.atDay(10),
        ).map { it["due_date"].toString() }
        assertThat(dueDates).containsExactly("${next.plusMonths(1).atDay(5)}")

        val expenseId = createExpense(gildo, cardId).id()
        mvc.post("/v1/cards/$cardId/archive") { with(asUser(gildo)) }
        mvc.put("/v1/expenses/$expenseId") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = expenseBody(cardId)
        }.andExpect { status { isOk() } }
    }

    @Test
    fun `abrir so o mes da fatura gera as ocorrencias da fixa do mes anterior que vencem nele`() {
        val cardId = createCard(gildo, card("Uniclass", closingDay = 22, dueDay = 5)).id()
        val current = YearMonth.now(UserTimeZone.zone)
        mvc.post("/v1/expenses") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = expenseBody(cardId, date = "${current.atDay(20)}")
                .replace("\"installmentCount\":1", "\"installmentCount\":1,\"recurring\":true")
        }.andExpect { status { isCreated() } }

        mvc.get("/v1/expenses?month=${current.plusMonths(2)}") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].installment.dueDate") { value("${current.plusMonths(2).atDay(5)}") }
        }
    }

    @Test
    fun `reativar cartao com nome ja usado e recusado e trocar cartao com parcela paga tambem`() {
        val first = createCard(gildo, card("Nubank")).id()
        mvc.post("/v1/cards/$first/archive") { with(asUser(gildo)) }
        createCard(gildo, card("Nubank")).andExpect { status { isCreated() } }
        mvc.post("/v1/cards/$first/unarchive") { with(asUser(gildo)) }.andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("CARD_NAME_TAKEN") }
        }
        val cardId = createCard(gildo, card("Inter")).id()
        val expenseId = createExpense(gildo, cardId).id()
        mvc.post("/v1/expenses/$expenseId/installments/1/pay") { with(asUser(gildo)) }
        mvc.put("/v1/expenses/$expenseId") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = expenseBody(null)
        }.andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("EXPENSE_HAS_PAID_INSTALLMENTS") }
        }
    }

    @Test
    fun `pagar a fatura marca so as parcelas do cartao que vencem no mes`() {
        val nubank = createCard(gildo, card("Nubank", closingDay = 25, dueDay = 5)).id()
        val inter = createCard(gildo, card("Inter", closingDay = 25, dueDay = 5, lastDigits = "9999")).id()
        val doNubank = createExpense(gildo, nubank, date = "2026-12-10", installmentCount = 2).id()
        val doInter = createExpense(gildo, inter, date = "2026-12-10").id()
        val semCartao = createExpense(gildo, null, date = "2026-12-10", paymentMethod = "PIX").id()
        val semCartaoAntes = paidNumbers(semCartao)

        mvc.post("/v1/cards/$nubank/invoices/2027-01/pay") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.installmentCount") { value(1) }
            jsonPath("$.month") { value("2027-01") }
        }
        assertThat(paidNumbers(doNubank)).containsExactly(1)
        assertThat(paidNumbers(doInter)).isEmpty()
        assertThat(paidNumbers(semCartao)).isEqualTo(semCartaoAntes)

        mvc.post("/v1/cards/$nubank/invoices/2027-01/pay") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.installmentCount") { value(0) } }
        mvc.post("/v1/cards/$nubank/invoices/2027-01/unpay") { with(asUser(gildo)) }
            .andExpect { status { isOk() } }
        assertThat(paidNumbers(doNubank)).isEmpty()
    }

    @Test
    fun `desfazer a fatura nao volta para pendente a parcela que ja estava paga`() {
        val nubank = createCard(gildo, card("Nubank", closingDay = 25, dueDay = 5)).id()
        val antes = createExpense(gildo, nubank, date = "2026-12-10").id()
        val depois = createExpense(gildo, nubank, date = "2026-12-12").id()
        mvc.post("/v1/expenses/$antes/installments/1/pay") { with(asUser(gildo)) }

        mvc.post("/v1/cards/$nubank/invoices/2027-01/pay") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.installmentCount") { value(1) } }
        mvc.post("/v1/cards/$nubank/invoices/2027-01/unpay") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.installmentCount") { value(1) } }

        assertThat(paidNumbers(antes)).containsExactly(1)
        assertThat(paidNumbers(depois)).isEmpty()
    }

    @Test
    fun `detalha a fatura do mes com as compras, fechamento e situacao`() {
        val nubank = createCard(gildo, card("Nubank", closingDay = 25, dueDay = 5)).id()
        createExpense(gildo, nubank, date = "2026-12-10", installmentCount = 2)
        createExpense(gildo, nubank, date = "2026-12-12")
        val owner = Ownership(gildo, null)
        val january = YearMonth.parse("2027-01")

        val open = invoices.detail(owner, nubank, january, LocalDate.parse("2026-12-20"))
        assertThat(open.status.name).isEqualTo("OPEN")
        assertThat(open.closingDate.toString()).isEqualTo("2026-12-25")
        assertThat(open.dueDate.toString()).isEqualTo("2027-01-05")
        assertThat(open.amountCents).isEqualTo(open.purchases.sumOf { it.amountCents })
        assertThat(open.purchases.map { it.date.toString() }).containsExactly("2026-12-12", "2026-12-10")
        assertThat(open.purchases.map { it.registeredAt }).isSortedAccordingTo(Comparator.reverseOrder())
        assertThat(open.purchases.map { it.installmentNumber }).containsExactly(1, 1)

        assertThat(invoices.detail(owner, nubank, january, LocalDate.parse("2026-12-25")).status.name)
            .isEqualTo("CLOSED")

        invoices.setPaid(owner, nubank, january, paid = true)
        val paid = invoices.detail(owner, nubank, january, LocalDate.parse("2026-12-25"))
        assertThat(paid.status.name).isEqualTo("PAID")
        assertThat(paid.purchases.map { it.paidAt != null }).containsOnly(true)

        val february = invoices.detail(owner, nubank, YearMonth.parse("2027-02"), LocalDate.parse("2026-12-25"))
        assertThat(february.purchases.map { it.installmentNumber }).containsExactly(2)
        assertThat(february.status.name).isEqualTo("OPEN")

        val empty = invoices.detail(owner, nubank, YearMonth.parse("2027-08"), LocalDate.parse("2026-12-25"))
        assertThat(empty.purchases).isEmpty()
        assertThat(empty.amountCents).isZero()
        assertThat(empty.status.name).isEqualTo("OPEN")
    }

    @Test
    fun `fatura com vencimento antes do fechamento fecha no mes anterior`() {
        val uniclass = createCard(gildo, card("Uniclass", closingDay = 22, dueDay = 5)).id()
        val detail = invoices.detail(Ownership(gildo, null), uniclass, YearMonth.parse("2027-02"), LocalDate.parse("2026-12-30"))
        assertThat(detail.closingDate.toString()).isEqualTo("2027-01-22")
        assertThat(detail.dueDate.toString()).isEqualTo("2027-02-05")
    }

    @Test
    fun `fatura de cartao de outro usuario e nao encontrada e a rota responde com as compras`() {
        val nubank = createCard(gildo, card("Nubank")).id()
        createExpense(gildo, nubank, date = "2026-12-10")
        mvc.get("/v1/cards/$nubank/invoices/2027-01") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.status") { exists() }
            jsonPath("$.purchases.length()") { value(1) }
            jsonPath("$.purchases[0].paid") { value(false) }
            jsonPath("$.purchases[0].registeredAt") { exists() }
        }
        mvc.get("/v1/cards/$nubank/invoices/2027-01") { with(asUser(other)) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `lista faturas em aberto ate o proximo vencimento e a paga recente`() {
        val nubank = createCard(gildo, card("Nubank", closingDay = 25, dueDay = 5)).id()
        createExpense(gildo, nubank, date = "2026-11-10")
        createExpense(gildo, nubank, date = "2026-12-10")
        createExpense(gildo, nubank, date = "2026-12-26")
        val today = LocalDate.parse("2026-12-22")
        val owner = Ownership(gildo, null)

        val before = invoices.list(owner, today)
        assertThat(before.map { it.month }).containsExactly(YearMonth.parse("2026-12"), YearMonth.parse("2027-01"))
        assertThat(before.map { it.paid }).containsOnly(false)
        assertThat(before.map { it.amountCents }).containsOnly(30000L)
        assertThat(before.map { it.dueDate.toString() }).containsExactly("2026-12-05", "2027-01-05")

        invoices.setPaid(owner, nubank, YearMonth.parse("2026-12"), paid = true)
        assertThat(invoices.list(owner, today).map { it.paid }).containsExactly(true, false)
    }

    @Test
    fun `lista despesas do mes filtradas por cartao ou sem cartao`() {
        val nubank = createCard(gildo, card("Nubank", closingDay = 25, dueDay = 5)).id()
        val inter = createCard(gildo, card("Inter", closingDay = 25, dueDay = 5, lastDigits = "9999")).id()
        val noNubank = createExpense(gildo, nubank, date = "2026-11-10").id()
        createExpense(gildo, inter, date = "2026-11-10")
        val semCartao = createExpense(gildo, null, date = "2026-12-20").id()

        fun ids(query: String) = mvc.get("/v1/expenses?month=2026-12$query") { with(asUser(gildo)) }
            .andReturn().response.contentAsString
            .let { com.jayway.jsonpath.JsonPath.read<List<String>>(it, "$[*].expense.id") }

        assertThat(ids("&cardId=$nubank")).containsExactly(noNubank.toString())
        assertThat(ids("&withoutCard=true")).containsExactly(semCartao.toString())
        assertThat(ids("")).hasSize(3)
        mvc.get("/v1/expenses?month=2026-12&cardId=$nubank&withoutCard=true") { with(asUser(gildo)) }
            .andExpect { status { isBadRequest() } }
    }

    @Test
    fun `pagar fatura de cartao de outro usuario responde NOT_FOUND`() {
        val cardId = createCard(gildo, card("Nubank")).id()
        mvc.post("/v1/cards/$cardId/invoices/2027-01/pay") { with(asUser(other)) }.andExpect { status { isNotFound() } }
    }

    private fun paidNumbers(expenseId: UUID): List<Int> =
        jdbc.queryForList(
            "select number from expense_installments where expense_id = ? and paid_at is not null order by number",
            Int::class.java,
            expenseId,
        ).filterNotNull()

    private fun card(name: String, closingDay: Int = 25, dueDay: Int = 5, lastDigits: String = "1234") =
        """{"name":"$name","brand":"MASTERCARD","lastDigits":"$lastDigits","color":"#5275D8",
            "closingDay":$closingDay,"dueDay":$dueDay}"""

    private fun expenseBody(
        cardId: UUID?,
        date: String = "2026-12-10",
        installmentCount: Int = 1,
        paymentMethod: String = "CREDIT",
        firstInstallmentNumber: Int = 1,
    ) = """
        {"description":"Notebook","amountCents":30000,"categoryId":"${categoryOf(gildo)}",
         "paymentMethod":"$paymentMethod","date":"$date","installmentCount":$installmentCount,
         "firstInstallmentNumber":$firstInstallmentNumber
         ${cardId?.let { ""","cardId":"$it"""" } ?: ""}}
    """

    private fun createExpense(
        user: UUID,
        cardId: UUID?,
        date: String = "2026-12-10",
        installmentCount: Int = 1,
        paymentMethod: String = "CREDIT",
    ): ResultActionsDsl =
        mvc.post("/v1/expenses") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = expenseBody(cardId, date, installmentCount, paymentMethod).replace(
                categoryOf(gildo).toString(),
                categoryOf(user).toString(),
            )
        }

    private fun createCard(user: UUID, body: String): ResultActionsDsl =
        mvc.post("/v1/cards") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body
        }

    private fun register(name: String, email: String): UUID {
        val body = mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun asUser(user: UUID) = jwt().jwt { it.subject(user.toString()) }

    private fun categoryOf(user: UUID): UUID =
        checkNotNull(
            jdbc.queryForObject<UUID>("select id from categories where user_id = ? and name = 'Lazer'", user),
        )

    private fun ResultActionsDsl.id(): UUID =
        UUID.fromString(json.readTree(andReturn().response.contentAsString)["id"].asString())
}

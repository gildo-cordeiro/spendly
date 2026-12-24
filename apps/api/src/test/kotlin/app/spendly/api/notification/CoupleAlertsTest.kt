package app.spendly.api.notification

import app.spendly.api.TestcontainersConfig
import app.spendly.api.notification.push.PushMessage
import app.spendly.api.notification.push.PushResult
import app.spendly.api.notification.push.PushSender
import app.spendly.api.notification.service.CoupleAlertDispatcher
import java.util.UUID
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import org.springframework.context.annotation.Primary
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

class RecordingPushSender : PushSender {
    val sent = CopyOnWriteArrayList<Pair<String, PushMessage>>()
    var result = PushResult.SENT

    override fun send(token: String, message: PushMessage): PushResult {
        sent += token to message
        return result
    }
}

@TestConfiguration
class RecordingPushConfig {
    @Bean
    @Primary
    fun recordingPushSender() = RecordingPushSender()
}

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class, RecordingPushConfig::class)
class CoupleAlertsTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
    @Autowired private val push: RecordingPushSender,
    @Autowired private val dispatcher: CoupleAlertDispatcher,
) {
    private lateinit var gildo: UUID
    private lateinit var jennifer: UUID

    @BeforeEach
    fun setUp() {
        clean()
        push.sent.clear()
        push.result = PushResult.SENT
        gildo = register("Gildo Cordeiro", "gildo@example.com")
        jennifer = register("Jennifer Souza", "jennifer@example.com")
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
            UUID.randomUUID(), accountId, jennifer,
        )
        registerDevice(gildo, "token-gildo")
        registerDevice(jennifer, "token-jennifer")
    }

    @AfterEach
    fun clean() {
        listOf(
            "expense_installments", "expenses", "cards", "incomes", "monthly_plans", "categories",
            "shared_account_invitations", "shared_account_members", "shared_accounts",
            "refresh_tokens", "auth_sessions", "email_verification_tokens", "users",
        ).forEach { jdbc.update("delete from $it") }
    }

    @Test
    fun `despesa no casal avisa so o par, com o valor`() {
        expense(gildo, "COUPLE", "Mercado", 12000).andExpect { status { isCreated() } }

        assertEquals(1, push.sent.size)
        val (token, message) = push.sent.single()
        assertEquals("token-jennifer", token)
        assertEquals("Gildo lançou no Casal", message.title)
        assertEquals("Mercado · R$ 120,00", message.body)
    }

    @Test
    fun `nada do perfil pessoal gera aviso`() {
        expense(gildo, "PERSONAL", "Cinema", 5000).andExpect { status { isCreated() } }
        income(gildo, "PERSONAL", "Freela", 80000).andExpect { status { isCreated() } }

        assertTrue(push.sent.isEmpty())
    }

    @Test
    fun `receita no casal avisa o par`() {
        income(jennifer, "COUPLE", "Freela", 80000).andExpect { status { isCreated() } }

        val (token, message) = push.sent.single()
        assertEquals("token-gildo", token)
        assertEquals("Jennifer lançou receita no Casal", message.title)
        assertEquals("Freela · R$ 800,00", message.body)
    }

    @Test
    fun `pagar a fatura do casal avisa o par e despagar nao`() {
        val card = card(gildo, "Nubank")
        creditExpense(gildo, card)
        push.sent.clear()

        mvc.post("/v1/cards/$card/invoices/2027-01/pay?profile=COUPLE") { with(asUser(gildo)) }
            .andExpect { status { isOk() } }
        val message = push.sent.single().second
        assertEquals("Fatura paga no Casal", message.title)
        assertEquals("Gildo marcou a fatura do Nubank (R$ 300,00) como paga", message.body)

        push.sent.clear()
        mvc.post("/v1/cards/$card/invoices/2027-01/unpay?profile=COUPLE") { with(asUser(gildo)) }
            .andExpect { status { isOk() } }
        assertTrue(push.sent.isEmpty())
    }

    @Test
    fun `preferencias do par filtram o tipo e escondem o valor`() {
        putAlerts(jennifer, enabled = true, expenses = true, incomes = false, invoices = true, showAmount = false)

        income(gildo, "COUPLE", "Freela", 80000).andExpect { status { isCreated() } }
        assertTrue(push.sent.isEmpty())

        expense(gildo, "COUPLE", "Mercado", 12000).andExpect { status { isCreated() } }
        val message = push.sent.single().second
        assertEquals("Gildo lançou uma despesa", message.title)
        assertEquals("No Casal", message.body)
    }

    @Test
    fun `desligar tudo silencia o par`() {
        putAlerts(jennifer, enabled = false, expenses = true, incomes = true, invoices = true, showAmount = true)

        expense(gildo, "COUPLE", "Mercado", 12000).andExpect { status { isCreated() } }

        assertTrue(push.sent.isEmpty())
    }

    @Test
    fun `token recusado pelo FCM e esquecido`() {
        push.result = PushResult.TOKEN_GONE

        expense(gildo, "COUPLE", "Mercado", 12000).andExpect { status { isCreated() } }

        assertEquals(0L, jdbc.queryForObject<Long>("select count(*) from device_tokens where token = 'token-jennifer'"))
        assertEquals(1L, jdbc.queryForObject<Long>("select count(*) from device_tokens where token = 'token-gildo'"))
    }

    @Test
    fun `lote de despesas vira um aviso so`() {
        mvc.post("/v1/expenses?profile=COUPLE") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = expenseBody(categoryId(gildo, "COUPLE"), "A", 1000)
        }
        push.sent.clear()
        val dispatch = dispatcher
        val activities = listOf(1000L, 2000L, 3000L).map {
            app.spendly.api.notification.service.CoupleActivity.ExpenseAdded(gildo, accountOf(gildo), "Compra", it)
        }
        dispatch.dispatch(activities)

        val message = push.sent.single().second
        assertEquals("Gildo lançou 3 compras no Casal", message.title)
        assertEquals("R$ 60,00 no total", message.body)
    }

    @Test
    fun `registrar o mesmo token para outro usuario troca o dono, e remover so vale para o dono`() {
        registerDevice(gildo, "token-compartilhado")
        registerDevice(jennifer, "token-compartilhado")
        assertEquals(
            jennifer,
            jdbc.queryForObject<UUID>("select user_id from device_tokens where token = 'token-compartilhado'"),
        )

        mvc.delete("/v1/account/devices") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"token": "token-compartilhado"}"""
        }.andExpect { status { isNoContent() } }
        assertEquals(1L, jdbc.queryForObject<Long>("select count(*) from device_tokens where token = 'token-compartilhado'"))

        mvc.delete("/v1/account/devices") {
            with(asUser(jennifer))
            contentType = MediaType.APPLICATION_JSON
            content = """{"token": "token-compartilhado"}"""
        }.andExpect { status { isNoContent() } }
        assertEquals(0L, jdbc.queryForObject<Long>("select count(*) from device_tokens where token = 'token-compartilhado'"))
    }

    @Test
    fun `sem preferencia salva tudo vem ligado e o token vazio e rejeitado`() {
        mvc.get("/v1/account/couple-alerts") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.enabled") { value(true) }
            jsonPath("$.showAmount") { value(true) }
        }
        mvc.put("/v1/account/devices") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"token": " "}"""
        }.andExpect { status { isBadRequest() } }
    }

    private fun putAlerts(
        user: UUID,
        enabled: Boolean,
        expenses: Boolean,
        incomes: Boolean,
        invoices: Boolean,
        showAmount: Boolean,
    ) {
        mvc.put("/v1/account/couple-alerts") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"enabled":$enabled,"expenses":$expenses,"incomes":$incomes,"invoices":$invoices,"showAmount":$showAmount}
            """
        }.andExpect { status { isOk() } }
    }

    private fun registerDevice(user: UUID, token: String) {
        mvc.put("/v1/account/devices") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"token": "$token"}"""
        }.andExpect { status { isNoContent() } }
    }

    private fun accountOf(user: UUID): UUID =
        jdbc.queryForObject<UUID>("select shared_account_id from shared_account_members where user_id = ?", user)!!

    private fun categoryId(user: UUID, profile: String): UUID {
        val body = mvc.get("/v1/categories?profile=$profile") { with(asUser(user)) }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body).first { it["name"].asString() == "Moradia" }["id"].asString())
    }

    private fun expenseBody(categoryId: UUID, description: String, amountCents: Long) = """
        {"description":"$description","amountCents":$amountCents,"categoryId":"$categoryId",
         "paymentMethod":"PIX","date":"2026-12-10","installmentCount":1}
    """

    private fun expense(user: UUID, profile: String, description: String, amountCents: Long): ResultActionsDsl =
        mvc.post("/v1/expenses?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = expenseBody(categoryId(user, profile), description, amountCents)
        }

    private fun income(user: UUID, profile: String, description: String, amountCents: Long) =
        mvc.post("/v1/incomes?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"$description","amountCents":$amountCents,"date":"2026-12-05"}"""
        }

    private fun card(user: UUID, name: String): UUID {
        val body = mvc.post("/v1/cards?profile=COUPLE") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"$name","brand":"VISA","color":"#5275D8","closingDay":25,"dueDay":5}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun creditExpense(user: UUID, cardId: UUID) {
        mvc.post("/v1/expenses?profile=COUPLE") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"Notebook","amountCents":30000,"categoryId":"${categoryId(user, "COUPLE")}",
                 "paymentMethod":"CREDIT","date":"2026-12-10","installmentCount":1,"cardId":"$cardId"}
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

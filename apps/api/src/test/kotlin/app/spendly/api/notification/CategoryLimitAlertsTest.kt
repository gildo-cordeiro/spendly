package app.spendly.api.notification

import app.spendly.api.TestcontainersConfig
import app.spendly.api.config.UserTimeZone
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import kotlin.test.assertEquals
import kotlin.test.assertTrue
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
@Import(TestcontainersConfig::class, RecordingPushConfig::class)
class CategoryLimitAlertsTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
    @Autowired private val push: RecordingPushSender,
) {
    private lateinit var gildo: UUID
    private lateinit var jennifer: UUID

    @BeforeEach
    fun setUp() {
        clean()
        push.sent.clear()
        gildo = register("Gildo Cordeiro", "gildo@example.com")
        jennifer = register("Jennifer Souza", "jennifer@example.com")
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
    fun `avisa em 80 por cento e ao estourar, uma vez por marca no mes`() {
        val category = limitedCategory(gildo, "PERSONAL", 10_000)

        expense(gildo, "PERSONAL", category, 8_200)
        val (token, warning) = push.sent.single()
        assertEquals("token-gildo", token)
        assertEquals("Moradia já está em 82% do limite", warning.title)
        assertEquals("R\$ 82,00 de R\$ 100,00 neste mês", warning.body)

        expense(gildo, "PERSONAL", category, 100)
        assertEquals(1, push.sent.size)

        expense(gildo, "PERSONAL", category, 2_000)
        assertEquals(2, push.sent.size)
        assertEquals("Moradia estourou o limite do mês", push.sent.last().second.title)

        expense(gildo, "PERSONAL", category, 500)
        assertEquals(2, push.sent.size)
    }

    @Test
    fun `cruzar as duas marcas de uma vez manda so o aviso de estouro`() {
        val category = limitedCategory(gildo, "PERSONAL", 10_000)

        expense(gildo, "PERSONAL", category, 12_000)

        assertEquals("Moradia estourou o limite do mês", push.sent.single().second.title)
    }

    @Test
    fun `abaixo de 80 por cento e sem limite nao avisa`() {
        val limited = limitedCategory(gildo, "PERSONAL", 10_000)
        expense(gildo, "PERSONAL", limited, 7_900)
        val other = categoryId(gildo, "PERSONAL", "Lazer")
        expense(gildo, "PERSONAL", other, 900_000)

        assertTrue(push.sent.isEmpty())
    }

    @Test
    fun `no casal os dois recebem o aviso`() {
        createCouple()
        val category = limitedCategory(gildo, "COUPLE", 10_000)

        expense(jennifer, "COUPLE", category, 9_000)

        assertEquals(listOf("token-gildo", "token-jennifer"), limitPushes().map { it.first }.sorted())
    }

    @Test
    fun `desligar o aviso de limite silencia so esse usuario`() {
        createCouple()
        val category = limitedCategory(gildo, "COUPLE", 10_000)
        putAlerts(jennifer, categoryLimits = false)

        expense(gildo, "COUPLE", category, 9_000)

        assertEquals(listOf("token-gildo"), limitPushes().map { it.first })
    }

    @Test
    fun `app antigo sem o campo mantem a preferencia de limite`() {
        putAlerts(gildo, categoryLimits = false)
        mvc.put("/v1/account/couple-alerts") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"enabled":true,"expenses":true,"incomes":true,"invoices":true,"showAmount":true}"""
        }.andExpect {
            status { isOk() }
            jsonPath("$.categoryLimits") { value(false) }
        }
    }

    @Test
    fun `esconder o valor tira os numeros do aviso`() {
        val category = limitedCategory(gildo, "PERSONAL", 10_000)
        mvc.put("/v1/account/couple-alerts") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"enabled":true,"expenses":true,"incomes":true,"invoices":true,"showAmount":false,"categoryLimits":true}
            """
        }.andExpect { status { isOk() } }

        expense(gildo, "PERSONAL", category, 9_000)

        assertEquals("Toque para ver", push.sent.single().second.body)
    }

    @Test
    fun `o gasto do mes devolve o uso do limite, inclusive sem gasto`() {
        val category = limitedCategory(gildo, "PERSONAL", 10_000)
        expense(gildo, "PERSONAL", category, 8_200)
        push.sent.clear()
        val month = YearMonth.now(UserTimeZone.zone)

        val spending = json.readTree(
            mvc.get("/v1/categories/spending?month=$month") { with(asUser(gildo)) }
                .andReturn().response.contentAsString,
        )

        val moradia = spending.first { it["category"]["name"].asString() == "Moradia" }
        assertEquals(8_200, moradia["totalCents"].asLong())
        assertEquals(8_200, moradia["limit"]["usedBasisPoints"].asLong())
        assertEquals("NEAR_LIMIT", moradia["limit"]["status"].asString())
        assertEquals(10_000, moradia["limit"]["limitCents"].asLong())
        assertEquals(1_800, moradia["limit"]["remainingCents"].asLong())

        mvc.put("/v1/categories/${categoryId(gildo, "PERSONAL", "Lazer")}") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"name":"Lazer","color":"#A995E8","icon":"sports_esports","budgetGroup":"WANTS","monthlyLimitCents":50000}
            """
        }.andExpect { status { isOk() } }
        val withoutSpending = json.readTree(
            mvc.get("/v1/categories/spending?month=$month") { with(asUser(gildo)) }
                .andReturn().response.contentAsString,
        ).first { it["category"]["name"].asString() == "Lazer" }
        assertEquals(0, withoutSpending["totalCents"].asLong())
        assertEquals("ON_TRACK", withoutSpending["limit"]["status"].asString())
    }

    @Test
    fun `limite negativo e recusado, zero remove, ausente mantem e receita nao guarda limite`() {
        val id = limitedCategory(gildo, "PERSONAL", 10_000)
        fun update(limit: String) = mvc.put("/v1/categories/$id") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Moradia","color":"#5275D8","icon":"home","budgetGroup":"NEEDS"$limit}"""
        }

        update(""","monthlyLimitCents":-5""").andExpect { status { isBadRequest() } }
        update("").andExpect { status { isOk() }; jsonPath("$.monthlyLimitCents") { value(10_000) } }
        update(""","monthlyLimitCents":0""").andExpect { status { isOk() }; jsonPath("$.monthlyLimitCents") { doesNotExist() } }

        val income = categoryId(gildo, "PERSONAL", "Salário", kind = "INCOME")
        mvc.put("/v1/categories/$income") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Salário","color":"#2E9E6B","icon":"payments","monthlyLimitCents":5000}"""
        }.andExpect {
            status { isOk() }
            jsonPath("$.monthlyLimitCents") { doesNotExist() }
        }
    }

    @Test
    fun `mudar o limite reabre os avisos do mes`() {
        val category = limitedCategory(gildo, "PERSONAL", 10_000)
        expense(gildo, "PERSONAL", category, 9_000)
        assertEquals(1, push.sent.size)

        mvc.put("/v1/categories/$category") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Moradia","color":"#5275D8","icon":"home","budgetGroup":"NEEDS","monthlyLimitCents":8000}"""
        }.andExpect { status { isOk() } }

        assertEquals(2, push.sent.size)
        assertEquals("Moradia estourou o limite do mês", push.sent.last().second.title)
    }

    private fun limitPushes() = push.sent.filter { it.second.title.contains("limite") }

    private fun limitedCategory(user: UUID, profile: String, limitCents: Long): UUID {
        val id = categoryId(user, profile, "Moradia")
        mvc.put("/v1/categories/$id?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"name":"Moradia","color":"#5275D8","icon":"home","budgetGroup":"NEEDS","monthlyLimitCents":$limitCents}
            """
        }.andExpect { status { isOk() } }
        return id
    }

    private fun categoryId(user: UUID, profile: String, name: String, kind: String = "EXPENSE"): UUID {
        val body = mvc.get("/v1/categories?profile=$profile&kind=$kind") { with(asUser(user)) }
            .andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body).first { it["name"].asString() == name }["id"].asString())
    }

    private fun expense(user: UUID, profile: String, categoryId: UUID, amountCents: Long) {
        val today = LocalDate.now(UserTimeZone.zone)
        mvc.post("/v1/expenses?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"Compra","amountCents":$amountCents,"categoryId":"$categoryId",
                 "paymentMethod":"PIX","date":"$today","installmentCount":1}
            """
        }.andExpect { status { isCreated() } }
    }

    private fun putAlerts(user: UUID, categoryLimits: Boolean) {
        mvc.put("/v1/account/couple-alerts") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"enabled":true,"expenses":true,"incomes":true,"invoices":true,"showAmount":true,"categoryLimits":$categoryLimits}
            """
        }.andExpect { status { isOk() } }
    }

    private fun createCouple() {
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
    }

    private fun registerDevice(user: UUID, token: String) {
        mvc.put("/v1/account/devices") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"token": "$token"}"""
        }.andExpect { status { isNoContent() } }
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

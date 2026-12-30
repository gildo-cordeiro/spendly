package app.spendly.api.mcp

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
import org.springframework.jdbc.core.queryForObject
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.post
import tools.jackson.databind.JsonNode
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class McpToolsTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    private lateinit var gildo: UUID

    @BeforeEach
    fun setUp() {
        cleanUp()
        gildo = register("Gildo", "gildo@example.com")
    }

    @AfterEach
    fun cleanUp() {
        jdbc.update("delete from login_attempts")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from account_balances")
        jdbc.update("delete from salary_days")
        jdbc.update("delete from incomes")
        jdbc.update("delete from recurring_expenses")
        jdbc.update("delete from recurring_incomes")
        jdbc.update("delete from monthly_plans")
        jdbc.update("delete from goal_contributions")
        jdbc.update("delete from goals")
        jdbc.update("delete from cards")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
    }

    @Test
    fun `cada ferramenta funciona com argumentos que seguem o esquema publicado`() {
        val category = categoryOf(gildo)
        val expense = """{"description":"Cafe","amountCents":900,"categoryId":"$category","paymentMethod":"PIX","date":"2026-12-10"}"""
        val tools = rpc("tools/list", "{}")["result"]["tools"]
        val schemas = (0 until tools.size()).associate { tools[it]["name"].asString() to tools[it]["inputSchema"] }
        val exercised = mutableSetOf<String>()
        fun run(tool: String, arguments: String): JsonNode {
            val args = json.readTree(arguments)
            kotlin.test.assertTrue(conforms(args, schemas.getValue(tool)), "$tool: $arguments fora do esquema ${schemas[tool]}")
            val result = call(tool, arguments)
            kotlin.test.assertNotEquals(true, result["isError"]?.asBoolean(), "$tool: $result")
            exercised += tool
            val text = result["content"][0]["text"].asString()
            return if (text.startsWith("{") || text.startsWith("[")) json.readTree(text) else json.readTree("{}")
        }
        val p = """"profile":"PERSONAL""""

        run("list_categories", """{$p,"kind":"EXPENSE","includeArchived":true}""")
        run("list_cards", """{$p,"includeArchived":false}""")
        val card = run("create_card", """{$p,"name":"Itau","brand":"VISA","color":"#112233","closingDay":22,"dueDay":5,"lastDigits":"9901"}""")["id"].asString()
        run("update_card", """{$p,"id":"$card","dueDay":6}""")
        run("pay_card_invoice", """{$p,"id":"$card","month":"2026-12"}""")
        run("unpay_card_invoice", """{$p,"id":"$card","month":"2026-12"}""")
        run("archive_card", """{$p,"id":"$card"}""")
        run("unarchive_card", """{$p,"id":"$card"}""")

        val created = run("create_category", """{$p,"name":"Pets","color":"#445566","icon":"pets","budgetGroup":"NEEDS"}""")["id"].asString()
        run("update_category", """{$p,"id":"$created","name":"Bichos"}""")
        run("archive_category", """{$p,"id":"$created"}""")
        run("unarchive_category", """{$p,"id":"$created"}""")
        run("get_category_spending", """{$p,"month":"2026-12"}""")
        run("delete_category", """{$p,"id":"$created"}""")

        val first = run("create_expense", """{$p,"expense":$expense}""")["id"].asString()
        run("create_expenses", """{$p,"items":[${expense.replace("Cafe", "Pao")}]}""")
        run("list_expenses", """{$p,"month":"2026-12"}""")
        run("list_daily_expenses", """{$p,"date":"2026-12-10"}""")
        run("get_expense", """{$p,"id":"$first"}""")
        run("update_expense", """{$p,"id":"$first","changes":{"description":"Cafe da manha"}}""")
        run("pay_installment", """{$p,"id":"$first","number":1}""")
        run("unpay_installment", """{$p,"id":"$first","number":1}""")
        run("delete_expense", """{$p,"id":"$first"}""")

        val income = run("create_income", """{$p,"description":"Salario","amountCents":500000,"date":"2026-12-05"}""")["id"].asString()
        run("list_incomes", """{$p,"month":"2026-12"}""")
        run("update_income", """{$p,"id":"$income","amountCents":510000}""")
        run("delete_income", """{$p,"id":"$income"}""")

        val future = run("create_income", """{$p,"description":"Salario futuro","amountCents":300000,"date":"2099-01-30"}""")["id"].asString()
        kotlin.test.assertEquals(future, run("get_account_balance", """{$p}""")["futureIncomes"][0]["id"].asString())
        run("mark_income_received", """{$p,"id":"$future"}""")
        run("start_account_balance", """{$p,"balanceCents":324600,"receivedIncomeIds":[]}""")

        run("get_salary_days", """{$p}""")
        run("set_salary_days", """{$p,"days":[15,30]}""")

        run("get_monthly_summary", """{$p,"month":"2026-12"}""")
        run("set_plan", """{$p,"month":"2026-12","needsBasisPoints":5000,"wantsBasisPoints":3000,"savingsBasisPoints":2000}""")
        run("get_plan", """{$p,"month":"2026-12"}""")
        run("repeat_previous_plan", """{$p,"month":"2027-01"}""")
        run("delete_plan", """{$p,"month":"2026-12"}""")
        run("get_history", """{$p,"from":"2026-10","to":"2026-12"}""")
        run("get_month_distribution", """{$p,"month":"2026-12"}""")
        run("get_installment_schedule", """{$p,"from":"2026-12","months":6}""")

        val goal = run("create_goal", """{$p,"name":"Viagem","targetCents":1000000,"deadline":"2027-12-31"}""")["goal"]["id"].asString()
        run("list_goals", """{$p}""")
        run("get_goal", """{$p,"id":"$goal"}""")
        run("update_goal", """{$p,"id":"$goal","targetCents":1200000}""")
        val withContribution = run("add_goal_contribution", """{$p,"id":"$goal","amountCents":50000,"date":"2026-12-10"}""")
        kotlin.test.assertNotNull(withContribution["contributions"][0]["id"])
        val withWithdrawal = run("withdraw_from_goal", """{$p,"id":"$goal","amountCents":10000,"date":"2026-12-11","note":"Imprevisto"}""")
        val withdrawal = withWithdrawal["contributions"][0]["id"].asString()
        run("remove_goal_contribution", """{$p,"id":"$goal","contributionId":"$withdrawal"}""")
        run("archive_goal", """{$p,"id":"$goal"}""")
        run("unarchive_goal", """{$p,"id":"$goal"}""")

        val reserve = run("create_goal", """{$p,"name":"Reserva","targetCents":600000,"emergencyReserve":true}""")["goal"]["id"].asString()
        val deposit = run("add_goal_contribution", """{$p,"id":"$reserve","amountCents":50000,"date":"2026-12-10"}""")["contributions"][0]["id"].asString()
        run("set_goal_contribution_kind", """{$p,"id":"$reserve","contributionId":"$deposit","kind":"YIELD"}""")
        val adjusted = run("adjust_reserve_to_balance", """{$p,"id":"$reserve","balanceCents":51000,"date":"2026-12-12"}""")
        kotlin.test.assertEquals(51000, adjusted["goal"]["savedCents"].asLong())

        kotlin.test.assertEquals(setOf("move_expense", "list_couple_members"), schemas.keys - exercised)
    }

    @Test
    fun `mes invalido responde erro claro`() {
        val result = call("list_expenses", """{"profile":"PERSONAL","month":"dezembro"}""")
        kotlin.test.assertEquals(true, result["isError"]?.asBoolean())
    }

    private fun conforms(value: JsonNode, schema: JsonNode): Boolean {
        schema["anyOf"]?.let { options -> return (0 until options.size()).any { conforms(value, options[it]) } }
        val declared = schema["type"]
        val types = when {
            declared == null -> return true
            declared.isArray -> (0 until declared.size()).map { declared[it].asString() }
            else -> listOf(declared.asString())
        }
        return types.any { type ->
            when (type) {
                "null" -> value.isNull
                "string" -> value.isString && (schema["enum"]?.let { e -> (0 until e.size()).any { e[it].asString() == value.asString() } } ?: true)
                "integer" -> value.isIntegralNumber
                "number" -> value.isNumber
                "boolean" -> value.isBoolean
                "array" -> value.isArray && (0 until value.size()).all { conforms(value[it], schema["items"] ?: return@all true) }
                "object" -> value.isObject && value.propertyNames().all { name ->
                    schema["properties"]?.get(name)?.let { conforms(value[name], it) } ?: true
                } && (schema["required"]?.let { req -> (0 until req.size()).all { value.has(req[it].asString()) } } ?: true)
                else -> false
            }
        }
    }

    @Test
    fun `lista as ferramentas`() {
        val tools = rpc("tools/list", "{}")["result"]["tools"]
        val names = (0 until tools.size()).map { tools[it]["name"].asString() }
        kotlin.test.assertEquals(53, names.toSet().size)
        kotlin.test.assertTrue(names.none { it.contains("password") || it.contains("session") || it.contains("invite") })
    }

    @Test
    fun `lanca uma despesa parcelada no perfil pessoal`() {
        val result = call(
            "create_expense",
            """{"profile":"PERSONAL","expense":{"description":"Notebook","amountCents":30000,
            "categoryId":"${categoryOf(gildo)}","paymentMethod":"CREDIT","date":"2026-12-10",
            "installmentCount":3,"firstInstallmentNumber":2}}""",
        )
        kotlin.test.assertNotEquals(true, result["isError"]?.asBoolean(), result.toString())
        kotlin.test.assertEquals(1, jdbc.queryForObject<Int>("select count(*) from expenses"))
    }

    @Test
    fun `inclui parcelas anteriores de uma compra em andamento`() {
        val created = call(
            "create_expense",
            """{"profile":"PERSONAL","expense":{"description":"Notebook","amountCents":30000,
            "categoryId":"${categoryOf(gildo)}","paymentMethod":"CREDIT","date":"2026-12-10",
            "installmentCount":3,"firstInstallmentNumber":3}}""",
        )
        val id = json.readTree(created["content"][0]["text"].asString())["id"].asString()
        kotlin.test.assertEquals(1, jdbc.queryForObject<Int>("select count(*) from expense_installments"))

        val updated = call(
            "update_expense",
            """{"profile":"PERSONAL","id":"$id","changes":{"firstInstallmentNumber":1,"date":"2026-10-10"}}""",
        )
        kotlin.test.assertNotEquals(true, updated["isError"]?.asBoolean(), updated.toString())
        kotlin.test.assertEquals(3, jdbc.queryForObject<Int>("select count(*) from expense_installments"))

        call("pay_installment", """{"profile":"PERSONAL","id":"$id","number":1}""")
        val blocked = call("update_expense", """{"profile":"PERSONAL","id":"$id","changes":{"amountCents":999}}""")
        kotlin.test.assertEquals(true, blocked["isError"]?.asBoolean(), blocked.toString())
        val refused = call("delete_expense", """{"profile":"PERSONAL","id":"$id"}""")
        kotlin.test.assertEquals(true, refused["isError"]?.asBoolean(), refused.toString())
    }

    @Test
    fun `outro usuario nao enxerga nem altera dados alheios`() {
        val id = json.readTree(
            call(
                "create_expense",
                """{"profile":"PERSONAL","expense":{"description":"Cafe","amountCents":900,
                "categoryId":"${categoryOf(gildo)}","paymentMethod":"PIX","date":"2026-12-10"}}""",
            )["content"][0]["text"].asString(),
        )["id"].asString()
        val other = register("Outra", "outra@example.com")
        listOf(
            "update_expense" to """{"profile":"PERSONAL","id":"$id","changes":{"description":"X"}}""",
            "delete_expense" to """{"profile":"PERSONAL","id":"$id"}""",
            "get_expense" to """{"profile":"PERSONAL","id":"$id"}""",
            "delete_category" to """{"profile":"PERSONAL","id":"${categoryOf(gildo)}"}""",
        ).forEach { (tool, args) ->
            val result = call(tool, args, other)
            kotlin.test.assertEquals(true, result["isError"]?.asBoolean(), "$tool: $result")
        }
        kotlin.test.assertEquals(1, jdbc.queryForObject<Int>("select count(*) from expenses"))
    }

    @Test
    fun `campos omitidos nao mudam e troca de pagamento tira o cartao`() {
        val card = json.readTree(
            call("create_card", """{"profile":"PERSONAL","name":"Itau","brand":"VISA","color":"#112233","closingDay":22,"dueDay":5}""")["content"][0]["text"].asString(),
        )["id"].asString()
        val id = json.readTree(
            call(
                "create_expense",
                """{"profile":"PERSONAL","expense":{"description":"Tenis","amountCents":30000,
                "categoryId":"${categoryOf(gildo)}","paymentMethod":"CREDIT","date":"2026-12-10","cardId":"$card"}}""",
            )["content"][0]["text"].asString(),
        )["id"].asString()
        val renamed = call("update_expense", """{"profile":"PERSONAL","id":"$id","changes":{"description":"Tenis novo"}}""")
        kotlin.test.assertNotEquals(true, renamed["isError"]?.asBoolean(), renamed.toString())
        kotlin.test.assertEquals(30000L, jdbc.queryForObject<Long>("select amount_cents from expenses"))
        kotlin.test.assertEquals(card, jdbc.queryForObject<UUID>("select card_id from expenses").toString())

        val pix = call("update_expense", """{"profile":"PERSONAL","id":"$id","changes":{"paymentMethod":"PIX"}}""")
        kotlin.test.assertNotEquals(true, pix["isError"]?.asBoolean(), pix.toString())
        kotlin.test.assertEquals(0, jdbc.queryForObject<Int>("select count(*) from expenses where card_id is not null"))
    }

    @Test
    fun `mover para o casal sem conta compartilhada e recusado`() {
        val id = json.readTree(
            call(
                "create_expense",
                """{"profile":"PERSONAL","expense":{"description":"Cafe","amountCents":900,
                "categoryId":"${categoryOf(gildo)}","paymentMethod":"PIX","date":"2026-12-10"}}""",
            )["content"][0]["text"].asString(),
        )["id"].asString()
        val result = call("move_expense", """{"profile":"PERSONAL","id":"$id","targetProfile":"COUPLE"}""")
        kotlin.test.assertEquals(true, result["isError"]?.asBoolean(), result.toString())
    }

    @Test
    fun `lote e tudo ou nada`() {
        val category = categoryOf(gildo)
        val good = """{"description":"Mercado","amountCents":4590,"categoryId":"$category","paymentMethod":"PIX","date":"2026-12-10"}"""
        val bad = """{"description":"","amountCents":4590,"categoryId":"$category","paymentMethod":"PIX","date":"2026-12-10"}"""

        val failed = call("create_expenses", """{"profile":"PERSONAL","items":[$good,$bad]}""")
        kotlin.test.assertEquals(true, failed["isError"]?.asBoolean(), failed.toString())
        kotlin.test.assertEquals(0, jdbc.queryForObject<Int>("select count(*) from expenses"))

        val other = good.replace("Mercado", "Farmacia")
        val ok = call("create_expenses", """{"profile":"PERSONAL","items":[$good,$other]}""")
        kotlin.test.assertNotEquals(true, ok["isError"]?.asBoolean(), ok.toString())
        kotlin.test.assertEquals(2, jdbc.queryForObject<Int>("select count(*) from expenses"))
    }

    @Test
    fun `recusa compra parecida ate o usuario confirmar`() {
        val category = categoryOf(gildo)
        val item = """{"description":"Mercado","amountCents":4590,"categoryId":"$category","paymentMethod":"PIX","date":"2026-12-10"}"""
        val args = """{"profile":"PERSONAL","expense":$item}"""

        kotlin.test.assertNotEquals(true, call("create_expense", args)["isError"]?.asBoolean())
        val repeated = call("create_expense", args)
        kotlin.test.assertEquals(true, repeated["isError"]?.asBoolean(), repeated.toString())
        kotlin.test.assertEquals(1, jdbc.queryForObject<Int>("select count(*) from expenses"))

        val twice = call("create_expenses", """{"profile":"PERSONAL","items":[$item.replace]}""".replace("$item.replace", "${item.replace("Mercado", "Padaria")},${item.replace("Mercado", "Padaria")}"))
        kotlin.test.assertEquals(true, twice["isError"]?.asBoolean(), twice.toString())

        val confirmed = call("create_expense", """{"profile":"PERSONAL","expense":$item,"confirmDuplicates":true}""")
        kotlin.test.assertNotEquals(true, confirmed["isError"]?.asBoolean(), confirmed.toString())
        kotlin.test.assertEquals(2, jdbc.queryForObject<Int>("select count(*) from expenses"))
    }

    @Test
    fun `perfil do casal sem conta compartilhada e recusado`() {
        val result = call("list_cards", """{"profile":"COUPLE"}""")
        kotlin.test.assertEquals(true, result["isError"]?.asBoolean(), result.toString())
    }

    @Test
    fun `sem token o endpoint responde 401`() {
        mvc.post("/mcp") {
            contentType = MediaType.APPLICATION_JSON
            accept = MediaType.APPLICATION_JSON
            content = """{"jsonrpc":"2.0","id":1,"method":"tools/list"}"""
        }.andExpect { status { isUnauthorized() } }
    }

    private fun call(tool: String, arguments: String, user: UUID = gildo): JsonNode =
        rpc("tools/call", """{"name":"$tool","arguments":$arguments}""", user)["result"]

    private fun rpc(method: String, params: String, user: UUID = gildo): JsonNode {
        val body = mvc.post("/mcp") {
            with(jwt().jwt { it.subject(user.toString()).claim("scope", "mcp") })
            contentType = MediaType.APPLICATION_JSON
            headers { set("Accept", "application/json, text/event-stream") }
            content = """{"jsonrpc":"2.0","id":1,"method":"$method","params":$params}"""
        }.andReturn().response.contentAsString
        return json.readTree(body)
    }

    private fun register(name: String, email: String): UUID {
        val body = mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun categoryOf(user: UUID): UUID =
        checkNotNull(jdbc.queryForObject<UUID>("select id from categories where user_id = ? and name = 'Lazer'", user))
}

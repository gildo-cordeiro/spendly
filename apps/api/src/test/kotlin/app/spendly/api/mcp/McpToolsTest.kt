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
        jdbc.update("delete from incomes")
        jdbc.update("delete from recurring_expenses")
        jdbc.update("delete from recurring_incomes")
        jdbc.update("delete from monthly_plans")
        jdbc.update("delete from cards")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
    }

    @Test
    fun `cada ferramenta funciona com argumentos que seguem o esquema publicado`() {
        val category = categoryOf(gildo)
        val expense = """{"description":"Cafe","amountCents":900,"categoryId":"$category","paymentMethod":"PIX","date":"2026-12-10"}"""
        val calls = mapOf(
            "list_categories" to """{"profile":"PERSONAL","kind":"EXPENSE"}""",
            "list_cards" to """{"profile":"PERSONAL"}""",
            "list_expenses" to """{"profile":"PERSONAL","month":"2026-12"}""",
            "create_expense" to """{"profile":"PERSONAL","expense":$expense}""",
            "create_expenses" to """{"profile":"PERSONAL","items":[${expense.replace("Cafe", "Pao")}]}""",
            "create_income" to """{"profile":"PERSONAL","description":"Salario","amountCents":500000,"date":"2026-12-05"}""",
            "get_monthly_summary" to """{"profile":"PERSONAL","month":"2026-12"}""",
        )
        val tools = rpc("tools/list", "{}")["result"]["tools"]
        val schemas = (0 until tools.size()).associate { tools[it]["name"].asString() to tools[it]["inputSchema"] }
        kotlin.test.assertEquals(calls.keys, schemas.keys)
        calls.forEach { (tool, arguments) ->
            val args = json.readTree(arguments)
            kotlin.test.assertTrue(conforms(args, schemas.getValue(tool)), "$tool: $arguments fora do esquema ${schemas[tool]}")
            val result = call(tool, arguments)
            kotlin.test.assertNotEquals(true, result["isError"]?.asBoolean(), "$tool: $result")
        }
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
        kotlin.test.assertEquals(
            setOf(
                "list_categories", "list_cards", "list_expenses", "create_expense", "create_expenses",
                "create_income", "get_monthly_summary",
            ),
            names.toSet(),
        )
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

    private fun call(tool: String, arguments: String): JsonNode =
        rpc("tools/call", """{"name":"$tool","arguments":$arguments}""")["result"]

    private fun rpc(method: String, params: String): JsonNode {
        val body = mvc.post("/mcp") {
            with(jwt().jwt { it.subject(gildo.toString()) })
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

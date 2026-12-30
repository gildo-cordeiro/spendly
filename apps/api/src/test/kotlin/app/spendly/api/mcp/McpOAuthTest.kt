package app.spendly.api.mcp

import app.spendly.api.TestcontainersConfig
import java.security.MessageDigest
import java.util.Base64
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
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import tools.jackson.databind.JsonNode
import tools.jackson.databind.ObjectMapper

private const val REDIRECT = "https://claude.ai/api/mcp/auth_callback"
private const val VERIFIER = "a-verifier-with-enough-entropy-0123456789-abcdefghijklmnop"

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class McpOAuthTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    private val challenge = Base64.getUrlEncoder().withoutPadding()
        .encodeToString(MessageDigest.getInstance("SHA-256").digest(VERIFIER.toByteArray()))

    @BeforeEach
    fun setUp() {
        cleanUp()
        mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "Gildo", "email": "gildo@example.com", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }
    }

    @AfterEach
    fun cleanUp() {
        jdbc.update("delete from oauth_authorization_codes")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from oauth_clients")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
    }

    @Test
    fun `descobre o servidor de autorizacao e o 401 aponta para os metadados`() {
        mvc.get("/.well-known/oauth-authorization-server").andExpect {
            status { isOk() }
            jsonPath("$.registration_endpoint") { exists() }
            jsonPath("$.code_challenge_methods_supported[0]") { value("S256") }
        }
        mvc.get("/.well-known/oauth-protected-resource").andExpect {
            status { isOk() }
            jsonPath("$.resource") { value(org.hamcrest.Matchers.endsWith("/mcp")) }
        }
        mvc.post("/mcp") {
            contentType = MediaType.APPLICATION_JSON
            content = "{}"
        }.andExpect {
            status { isUnauthorized() }
            header { string("WWW-Authenticate", org.hamcrest.Matchers.containsString("resource_metadata=")) }
        }
    }

    @Test
    fun `fluxo completo - registra, autoriza, troca o codigo, usa o MCP, renova e desconecta`() {
        val clientId = registerClient()
        val code = authorize(clientId)

        val tokens = token("grant_type=authorization_code&client_id=$clientId&code=$code&redirect_uri=$REDIRECT&code_verifier=$VERIFIER")
        val access = tokens["access_token"].asString()

        mvc.post("/mcp") {
            header("Authorization", "Bearer $access")
            contentType = MediaType.APPLICATION_JSON
            headers { set("Accept", "application/json, text/event-stream") }
            content = """{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"list_cards","arguments":{"profile":"PERSONAL"}}}"""
        }.andExpect { status { isOk() }; jsonPath("$.result.isError") { value(false) } }

        val refreshed = token("grant_type=refresh_token&client_id=$clientId&refresh_token=${tokens["refresh_token"].asString()}")
        kotlin.test.assertNotEquals(tokens["refresh_token"].asString(), refreshed["refresh_token"].asString())

        mvc.post("/v1/auth/login") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"email":"gildo@example.com","password":"senha-forte-123"}"""
        }.andExpect { status { isOk() } }
        kotlin.test.assertEquals(
            1,
            jdbc.queryForObject<Int>("select count(*) from auth_sessions where device_name like 'Claude (%'"),
        )
    }

    @Test
    fun `token do conector so vale no MCP e token do app nao abre o MCP`() {
        val clientId = registerClient()
        val tokens = token("grant_type=authorization_code&client_id=$clientId&code=${authorize(clientId)}&redirect_uri=$REDIRECT&code_verifier=$VERIFIER")
        val connectorAccess = tokens["access_token"].asString()

        mvc.get("/v1/account") { header("Authorization", "Bearer $connectorAccess") }.andExpect { status { isForbidden() } }
        mvc.get("/v1/auth/sessions") { header("Authorization", "Bearer $connectorAccess") }.andExpect { status { isForbidden() } }

        val login = json.readTree(
            mvc.post("/v1/auth/login") {
                contentType = MediaType.APPLICATION_JSON
                content = """{"email":"gildo@example.com","password":"senha-forte-123"}"""
            }.andExpect { status { isOk() } }.andReturn().response.contentAsString,
        )
        val appAccess = login["accessToken"].asString()
        mvc.get("/v1/account") { header("Authorization", "Bearer $appAccess") }.andExpect { status { isOk() } }
        mvc.post("/mcp") {
            header("Authorization", "Bearer $appAccess")
            contentType = MediaType.APPLICATION_JSON
            content = "{}"
        }.andExpect {
            status { isUnauthorized() }
            header { string("WWW-Authenticate", org.hamcrest.Matchers.containsString("invalid_token")) }
        }
    }

    @Test
    fun `refresh do conector fica preso ao cliente e nao vale na rota do app`() {
        val clientId = registerClient()
        val otherClient = registerClient()
        val tokens = token("grant_type=authorization_code&client_id=$clientId&code=${authorize(clientId)}&redirect_uri=$REDIRECT&code_verifier=$VERIFIER")
        val refresh = tokens["refresh_token"].asString()

        mvc.post("/oauth/token") {
            contentType = MediaType.APPLICATION_FORM_URLENCODED
            content = "grant_type=refresh_token&client_id=$otherClient&refresh_token=$refresh"
        }.andExpect { status { isBadRequest() }; jsonPath("$.error") { value("invalid_grant") } }

        mvc.post("/v1/auth/refresh") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"refreshToken":"$refresh"}"""
        }.andExpect { status { isUnauthorized() } }

        token("grant_type=refresh_token&client_id=$clientId&refresh_token=$refresh")

        val login = json.readTree(
            mvc.post("/v1/auth/login") {
                contentType = MediaType.APPLICATION_JSON
                content = """{"email":"gildo@example.com","password":"senha-forte-123"}"""
            }.andReturn().response.contentAsString,
        )
        mvc.post("/oauth/token") {
            contentType = MediaType.APPLICATION_FORM_URLENCODED
            content = "grant_type=refresh_token&client_id=$clientId&refresh_token=${login["refreshToken"].asString()}"
        }.andExpect { status { isBadRequest() }; jsonPath("$.error") { value("invalid_grant") } }
    }

    @Test
    fun `codigo so vale uma vez e exige o verifier certo`() {
        val clientId = registerClient()
        val wrong = authorize(clientId)
        mvc.post("/oauth/token") {
            contentType = MediaType.APPLICATION_FORM_URLENCODED
            content = "grant_type=authorization_code&client_id=$clientId&code=$wrong&redirect_uri=$REDIRECT&code_verifier=errado"
        }.andExpect { status { isBadRequest() }; jsonPath("$.error") { value("invalid_grant") } }

        val code = authorize(clientId)
        val body = "grant_type=authorization_code&client_id=$clientId&code=$code&redirect_uri=$REDIRECT&code_verifier=$VERIFIER"
        token(body)
        mvc.post("/oauth/token") {
            contentType = MediaType.APPLICATION_FORM_URLENCODED
            content = body
        }.andExpect { status { isBadRequest() } }
    }

    @Test
    fun `recusa redirect nao registrado, senha errada e registro com http`() {
        val clientId = registerClient()
        mvc.get("/oauth/authorize?client_id=$clientId&redirect_uri=https://evil.example/cb&response_type=code" +
            "&code_challenge=$challenge&code_challenge_method=S256").andExpect { status { isBadRequest() } }

        mvc.post("/oauth/authorize") {
            contentType = MediaType.APPLICATION_FORM_URLENCODED
            content = authorizeBody(clientId) + "&email=gildo@example.com&password=errada&action=approve"
        }.andExpect { status { isUnauthorized() } }

        mvc.post("/oauth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"client_name":"x","redirect_uris":["http://evil.example/cb"]}"""
        }.andExpect { status { isBadRequest() }; jsonPath("$.error") { value("invalid_redirect_uri") } }
    }

    @Test
    fun `formulario de login enviado pelo navegador com Origin da propria API passa pelo CORS`() {
        val clientId = registerClient()
        val apiOrigin = "https://spendly-api-1025715122868.southamerica-east1.run.app"
        mvc.post("/oauth/authorize") {
            header("Origin", apiOrigin)
            contentType = MediaType.APPLICATION_FORM_URLENCODED
            content = authorizeBody(clientId) + "&email=gildo@example.com&password=senha-forte-123&action=approve"
        }.andExpect { status { isFound() } }
    }

    @Test
    fun `outra origem continua barrada no login e no resto da API`() {
        val clientId = registerClient()
        mvc.post("/oauth/authorize") {
            header("Origin", "https://evil.example")
            contentType = MediaType.APPLICATION_FORM_URLENCODED
            content = authorizeBody(clientId) + "&email=gildo@example.com&password=senha-forte-123&action=approve"
        }.andExpect { status { isForbidden() } }
        mvc.post("/v1/auth/login") {
            header("Origin", "https://spendly-api-1025715122868.southamerica-east1.run.app")
            contentType = MediaType.APPLICATION_JSON
            content = """{"email":"gildo@example.com","password":"senha-forte-123"}"""
        }.andExpect { status { isForbidden() } }
    }

    private fun registerClient(): String {
        val body = mvc.post("/oauth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"client_name":"Claude","redirect_uris":["$REDIRECT"]}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return json.readTree(body)["client_id"].asString()
    }

    private fun authorizeBody(clientId: String) = "client_id=$clientId&redirect_uri=$REDIRECT&response_type=code" +
        "&code_challenge=$challenge&code_challenge_method=S256&state=xyz"

    private fun authorize(clientId: String): String {
        mvc.get("/oauth/authorize?" + authorizeBody(clientId)).andExpect { status { isOk() } }
        val location = mvc.post("/oauth/authorize") {
            contentType = MediaType.APPLICATION_FORM_URLENCODED
            content = authorizeBody(clientId) + "&email=gildo@example.com&password=senha-forte-123&action=approve"
        }.andExpect { status { isFound() } }.andReturn().response.getHeader("Location")!!
        kotlin.test.assertTrue(location.startsWith("$REDIRECT?code=") && location.endsWith("&state=xyz"), location)
        return location.substringAfter("code=").substringBefore("&")
    }

    private fun token(form: String): JsonNode = json.readTree(
        mvc.post("/oauth/token") {
            contentType = MediaType.APPLICATION_FORM_URLENCODED
            content = form
        }.andExpect { status { isOk() } }.andReturn().response.contentAsString,
    )
}

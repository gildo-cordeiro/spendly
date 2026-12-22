package app.spendly.api.mcp

import app.spendly.api.TestcontainersConfig
import java.security.MessageDigest
import java.util.Base64
import java.util.UUID
import org.hamcrest.Matchers.containsString
import org.hamcrest.Matchers.startsWith
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import tools.jackson.databind.ObjectMapper

private const val REDIRECT = "https://claude.ai/api/mcp/auth_callback"
private const val VERIFIER = "a-verifier-with-enough-entropy-0123456789-abcdefghijklmnop"
private const val CONSENT = "https://spendly-web-cgr.pages.dev/autorizar"

@SpringBootTest(properties = ["spendly.mcp.consent-url=$CONSENT"])
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class ConnectorConsentTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    private val challenge = Base64.getUrlEncoder().withoutPadding()
        .encodeToString(MessageDigest.getInstance("SHA-256").digest(VERIFIER.toByteArray()))
    private lateinit var webToken: String
    private lateinit var clientId: String

    @BeforeEach
    fun setUp() {
        cleanUp()
        mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "Gildo", "email": "consent@example.com", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }
        webToken = json.readTree(
            mvc.post("/v1/auth/login") {
                contentType = MediaType.APPLICATION_JSON
                content = """{"email":"consent@example.com","password":"senha-forte-123"}"""
            }.andReturn().response.contentAsString,
        )["accessToken"].asString()
        val client = mvc.post("/oauth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"client_name":"Claude","redirect_uris":["$REDIRECT"]}"""
        }.andReturn().response.contentAsString
        clientId = json.readTree(client)["client_id"].asString()
    }

    @AfterEach
    fun cleanUp() {
        jdbc.update("delete from oauth_authorization_codes")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from oauth_clients")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
    }

    @Test
    fun `authorize redireciona para a tela da web com o pedido`() {
        mvc.get("/oauth/authorize?client_id=$clientId&redirect_uri=$REDIRECT&response_type=code" +
            "&code_challenge=$challenge&code_challenge_method=S256&state=xyz").andExpect {
            status { isFound() }
            header { string("Location", startsWith("$CONSENT?clientId=$clientId")) }
            header { string("Location", containsString("state=xyz")) }
        }
    }

    @Test
    fun `mostra quem pede acesso e o destino`() {
        mvc.get("/v1/oauth/consent?clientId=$clientId&redirectUri=$REDIRECT&responseType=code" +
            "&codeChallenge=$challenge&codeChallengeMethod=S256") { header("Authorization", "Bearer $webToken") }.andExpect {
            status { isOk() }
            jsonPath("$.clientName") { value("Claude") }
            jsonPath("$.redirectHost") { value("claude.ai") }
            jsonPath("$.permissions.length()") { value(2) }
        }
    }

    @Test
    fun `so autoriza com a escolha explicita e o codigo serve no token`() {
        val result = decide(approve = true)
        val url = json.readTree(result)["redirectUrl"].asString()
        kotlin.test.assertTrue(url.startsWith("$REDIRECT?code=") && url.endsWith("&state=xyz"), url)
        val code = url.substringAfter("code=").substringBefore("&")
        mvc.post("/oauth/token") {
            contentType = MediaType.APPLICATION_FORM_URLENCODED
            content = "grant_type=authorization_code&client_id=$clientId&code=$code&redirect_uri=$REDIRECT&code_verifier=$VERIFIER"
        }.andExpect { status { isOk() }; jsonPath("$.access_token") { exists() } }
    }

    @Test
    fun `recusar devolve access_denied sem emitir codigo`() {
        val url = json.readTree(decide(approve = false))["redirectUrl"].asString()
        kotlin.test.assertEquals("$REDIRECT?error=access_denied&state=xyz", url)
        kotlin.test.assertEquals(0, jdbc.queryForObject("select count(*) from oauth_authorization_codes", Int::class.java))
    }

    @Test
    fun `recusa redirect diferente do registrado e pedido sem login`() {
        mvc.post("/v1/oauth/consent") {
            header("Authorization", "Bearer $webToken")
            contentType = MediaType.APPLICATION_JSON
            content = body(true).replace(REDIRECT, "https://claude.ai/outro")
        }.andExpect { status { isBadRequest() }; jsonPath("$.code") { value("INVALID_OAUTH_REQUEST") } }

        mvc.post("/v1/oauth/consent") {
            contentType = MediaType.APPLICATION_JSON
            content = body(true)
        }.andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `preview exige login e token de conector nao autoriza outros aplicativos`() {
        mvc.get("/v1/oauth/consent?clientId=$clientId&redirectUri=$REDIRECT&responseType=code" +
            "&codeChallenge=$challenge&codeChallengeMethod=S256").andExpect { status { isUnauthorized() } }

        val url = json.readTree(decide(approve = true))["redirectUrl"].asString()
        val code = url.substringAfter("code=").substringBefore("&")
        val connectorToken = json.readTree(
            mvc.post("/oauth/token") {
                contentType = MediaType.APPLICATION_FORM_URLENCODED
                content = "grant_type=authorization_code&client_id=$clientId&code=$code&redirect_uri=$REDIRECT&code_verifier=$VERIFIER"
            }.andReturn().response.contentAsString,
        )["access_token"].asString()
        mvc.post("/v1/oauth/consent") {
            header("Authorization", "Bearer $connectorToken")
            contentType = MediaType.APPLICATION_JSON
            content = body(true)
        }.andExpect { status { isForbidden() } }
    }

    @Test
    fun `recusa PKCE plain, response_type errado e aplicativo desconhecido`() {
        mvc.post("/v1/oauth/consent") {
            header("Authorization", "Bearer $webToken")
            contentType = MediaType.APPLICATION_JSON
            content = body(true).replace("S256", "plain")
        }.andExpect { status { isBadRequest() } }
        mvc.post("/v1/oauth/consent") {
            header("Authorization", "Bearer $webToken")
            contentType = MediaType.APPLICATION_JSON
            content = body(true).replace("\"code\"", "\"token\"")
        }.andExpect { status { isBadRequest() } }
        mvc.post("/v1/oauth/consent") {
            header("Authorization", "Bearer $webToken")
            contentType = MediaType.APPLICATION_JSON
            content = body(true).replace(clientId, UUID.randomUUID().toString())
        }.andExpect { status { isBadRequest() } }
    }

    private fun decide(approve: Boolean): String = mvc.post("/v1/oauth/consent") {
        header("Authorization", "Bearer $webToken")
        contentType = MediaType.APPLICATION_JSON
        content = body(approve)
    }.andExpect { status { isOk() } }.andReturn().response.contentAsString

    private fun body(approve: Boolean) = """{"approve":$approve,"request":{"clientId":"$clientId",
        "redirectUri":"$REDIRECT","responseType":"code","codeChallenge":"$challenge",
        "codeChallengeMethod":"S256","state":"xyz"}}"""

}

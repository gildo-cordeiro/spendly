package app.spendly.api.auth

import app.spendly.api.TestcontainersConfig
import app.spendly.api.auth.web.WEB_REFRESH_COOKIE
import jakarta.servlet.http.Cookie
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.HttpHeaders
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.jdbc.core.queryForObject
import org.springframework.mock.web.MockHttpServletResponse
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import tools.jackson.databind.ObjectMapper

private const val PASSWORD = "senha-forte-123"

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class WebAuthenticationTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {

    @BeforeEach
    fun clean() {
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
        mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "Gildo", "email": "gildo@example.com", "password": "$PASSWORD"}"""
        }.andExpect { status { isCreated() } }
    }

    @Test
    fun `login keeps the refresh token out of the body and in a strict HttpOnly cookie`() {
        val response = login().andExpect {
            status { isOk() }
            jsonPath("$.tokenType") { value("Bearer") }
            jsonPath("$.user.name") { value("Gildo") }
            jsonPath("$.refreshToken") { doesNotExist() }
        }.andReturn().response

        val setCookie = response.getHeader(HttpHeaders.SET_COOKIE)!!
        assertThat(setCookie)
            .startsWith("$WEB_REFRESH_COOKIE=")
            .contains("Path=/v1/auth/web", "HttpOnly", "Secure", "SameSite=Strict", "Max-Age=")
        val accessToken = json.readTree(response.contentAsString)["accessToken"].asString()
        mvc.get("/v1/account") { header(HttpHeaders.AUTHORIZATION, "Bearer $accessToken") }
            .andExpect { status { isOk() } }
    }

    @Test
    fun `refresh rotates the cookie and rejects the previous one`() {
        val first = refreshCookie(login().andReturn().response)

        val secondResponse = refresh(first).andExpect {
            status { isOk() }
            jsonPath("$.accessToken") { exists() }
            jsonPath("$.refreshToken") { doesNotExist() }
        }.andReturn().response
        val second = refreshCookie(secondResponse)

        assertThat(second.value).isNotEqualTo(first.value)
        refresh(first).andExpect {
            status { isUnauthorized() }
            jsonPath("$.code") { value("INVALID_REFRESH_TOKEN") }
        }
        refresh(second).andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `refresh without cookie is unauthorized`() {
        mvc.post("/v1/auth/web/refresh").andExpect {
            status { isUnauthorized() }
            jsonPath("$.code") { value("INVALID_REFRESH_TOKEN") }
        }
    }

    @Test
    fun `failed refresh clears the dead cookie`() {
        val response = refresh(Cookie(WEB_REFRESH_COOKIE, "nao-existe"))
            .andExpect { status { isUnauthorized() } }
            .andReturn().response

        assertThat(response.getHeader(HttpHeaders.SET_COOKIE)).contains("$WEB_REFRESH_COOKIE=", "Max-Age=0")
    }

    @Test
    fun `wrong password sets no cookie`() {
        val response = mvc.post("/v1/auth/web/login") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"email": "gildo@example.com", "password": "senha-errada-000"}"""
        }.andExpect {
            status { isUnauthorized() }
            jsonPath("$.code") { value("INVALID_CREDENTIALS") }
        }.andReturn().response

        assertThat(response.getHeader(HttpHeaders.SET_COOKIE)).isNull()
    }

    @Test
    fun `cookie lasts as long as the refresh token`() {
        val maxAge = requireNotNull(login().andReturn().response.getCookie(WEB_REFRESH_COOKIE)).maxAge

        assertThat(maxAge).isBetween(30 * 24 * 3600 - 60, 30 * 24 * 3600)
    }

    @Test
    fun `logging in again ends the session of the previous cookie`() {
        val previous = refreshCookie(login().andReturn().response)

        mvc.post("/v1/auth/web/login") {
            cookie(previous)
            contentType = MediaType.APPLICATION_JSON
            content = """{"email": "gildo@example.com", "password": "$PASSWORD"}"""
        }.andExpect { status { isOk() } }

        refresh(previous).andExpect { status { isUnauthorized() } }
        assertThat(jdbc.queryForObject<Int>("select count(*) from auth_sessions where revoked_at is null")).isEqualTo(1)
    }

    @Test
    fun `logout revokes the session and clears the cookie`() {
        val cookie = refreshCookie(login().andReturn().response)

        val response = mvc.post("/v1/auth/web/logout") { cookie(cookie) }
            .andExpect { status { isNoContent() } }
            .andReturn().response

        assertThat(response.getHeader(HttpHeaders.SET_COOKIE)).contains("$WEB_REFRESH_COOKIE=", "Max-Age=0")
        assertThat(jdbc.queryForObject<Boolean>("select revoked_at is not null from auth_sessions")).isTrue()
        refresh(cookie).andExpect { status { isUnauthorized() } }
        mvc.post("/v1/auth/web/logout").andExpect { status { isNoContent() } }
        mvc.post("/v1/auth/web/logout") { cookie(Cookie(WEB_REFRESH_COOKIE, "nao-existe")) }
            .andExpect { status { isNoContent() } }
    }

    private fun login() = mvc.post("/v1/auth/web/login") {
        contentType = MediaType.APPLICATION_JSON
        content = """{"email": "gildo@example.com", "password": "$PASSWORD", "deviceName": "Navegador"}"""
    }

    private fun refresh(cookie: Cookie) = mvc.post("/v1/auth/web/refresh") { cookie(cookie) }

    private fun refreshCookie(response: MockHttpServletResponse): Cookie =
        requireNotNull(response.getCookie(WEB_REFRESH_COOKIE)).let { Cookie(it.name, it.value) }
}

package app.spendly.api.config

import app.spendly.api.TestcontainersConfig
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.HttpHeaders
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.options

private const val WEB_ORIGIN = "https://spendly-web.pages.dev"

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class CorsTest(@Autowired private val mvc: MockMvc) {

    @Test
    fun `preflight from web origin is allowed`() {
        mvc.options("/v1/qualquer-coisa") {
            header(HttpHeaders.ORIGIN, WEB_ORIGIN)
            header(HttpHeaders.ACCESS_CONTROL_REQUEST_METHOD, "POST")
            header(HttpHeaders.ACCESS_CONTROL_REQUEST_HEADERS, "Authorization, Content-Type")
        }.andExpect {
            status { isOk() }
            header { string(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN, WEB_ORIGIN) }
            header { doesNotExist(HttpHeaders.ACCESS_CONTROL_ALLOW_CREDENTIALS) }
        }
    }

    @Test
    fun `simple request from local web is allowed`() {
        mvc.get("/health") { header(HttpHeaders.ORIGIN, "http://localhost:5173") }.andExpect {
            status { isOk() }
            header { string(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN, "http://localhost:5173") }
        }
    }

    @Test
    fun `preflight from unknown origin is rejected`() {
        mvc.options("/v1/qualquer-coisa") {
            header(HttpHeaders.ORIGIN, "https://site-malicioso.example")
            header(HttpHeaders.ACCESS_CONTROL_REQUEST_METHOD, "POST")
        }.andExpect {
            status { isForbidden() }
            header { doesNotExist(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN) }
        }
    }

    @Test
    fun `request from unknown origin is rejected`() {
        mvc.get("/health") { header(HttpHeaders.ORIGIN, "https://site-malicioso.example") }
            .andExpect { status { isForbidden() } }
    }
}

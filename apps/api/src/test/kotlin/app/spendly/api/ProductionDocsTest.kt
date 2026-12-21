package app.spendly.api

import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get

@SpringBootTest(
    properties = [
        "JWT_SECRET=cHJvZHVjYW8tc29tZW50ZS1jaGF2ZS1qd3Qtc3BlbmRseS0zMi1ieXRlcy1vdS1tYWlz",
        "CORS_ALLOWED_ORIGINS=http://localhost:5173",
        "DB_URL=jdbc:postgresql://localhost/ignorado",
        "DB_USERNAME=ignorado",
        "DB_PASSWORD=ignorado",
    ],
)
@AutoConfigureMockMvc
@ActiveProfiles("test", "prod")
@Import(TestcontainersConfig::class)
class ProductionDocsTest(@Autowired private val mvc: MockMvc) {

    @Test
    fun `producao nao publica a documentacao da API`() {
        mvc.get("/v3/api-docs").andExpect { status { isNotFound() } }
        mvc.get("/swagger-ui.html").andExpect { status { is4xxClientError() } }
    }

    @Test
    fun `a saude continua publica`() {
        mvc.get("/health").andExpect { status { isOk() } }
    }
}

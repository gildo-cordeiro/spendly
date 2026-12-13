package app.spendly.api

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import jakarta.validation.Valid
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.PositiveOrZero
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import org.hamcrest.Matchers.hasItem
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.MediaType
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class, ApiConventionsTest.SampleController::class)
class ApiConventionsTest(@Autowired private val mvc: MockMvc) {

    @Test
    fun `business endpoints are served under v1`() {
        mvc.get("/v1/samples/2026-12") { with(user("gildo")) }.andExpect { status { isOk() } }
        mvc.get("/samples/2026-12") { with(user("gildo")) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `money is integer cents and dates are ISO 8601`() {
        mvc.get("/v1/samples/2026-12") { with(user("gildo")) }.andExpect {
            jsonPath("$.amountCents") { value(123456) }
            jsonPath("$.referenceMonth") { value("2026-12") }
            jsonPath("$.dueDate") { value("2026-12-31") }
            jsonPath("$.createdAt") { value("2026-12-13T17:00:00Z") }
        }
    }

    @Test
    fun `validation errors are problem details with field list`() {
        mvc.post("/v1/samples") {
            with(user("gildo"))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":" ","amountCents":-1}"""
        }.andExpect {
            status { isBadRequest() }
            content { contentType(MediaType.APPLICATION_PROBLEM_JSON) }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
            jsonPath("$.title") { value("Dados inválidos") }
            jsonPath("$.type") { value("urn:spendly:problem:validation-failed") }
            jsonPath("$.errors[*].field") { value(hasItem("description")) }
            jsonPath("$.errors[*].field") { value(hasItem("amountCents")) }
            jsonPath("$.errors[*].message") { value(hasItem("não deve estar em branco")) }
        }
    }

    @Test
    fun `malformed body is bad request`() {
        mvc.post("/v1/samples") {
            with(user("gildo"))
            contentType = MediaType.APPLICATION_JSON
            content = "{"
        }.andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("BAD_REQUEST") }
        }
    }

    @Test
    fun `business errors keep their code and detail`() {
        mvc.get("/v1/samples/2026-01") { with(user("gildo")) }.andExpect {
            status { isNotFound() }
            jsonPath("$.code") { value("NOT_FOUND") }
            jsonPath("$.detail") { value("Nenhum exemplo neste mês.") }
        }
    }

    @Test
    fun `unexpected errors hide internal details`() {
        mvc.get("/v1/samples/boom") { with(user("gildo")) }.andExpect {
            status { isInternalServerError() }
            jsonPath("$.code") { value("INTERNAL_ERROR") }
            jsonPath("$.detail") { value(ErrorCode.INTERNAL_ERROR.defaultDetail) }
        }
    }

    @Test
    fun `wrong method is problem details`() {
        mvc.post("/v1/samples/2026-12") { with(user("gildo")) }.andExpect {
            status { isMethodNotAllowed() }
            jsonPath("$.code") { value("METHOD_NOT_ALLOWED") }
        }
    }

    @Test
    fun `missing authentication is problem details`() {
        mvc.get("/v1/samples/2026-12").andExpect {
            status { isUnauthorized() }
            content { contentType(MediaType.APPLICATION_PROBLEM_JSON) }
            jsonPath("$.code") { value("UNAUTHORIZED") }
        }
    }

    @Test
    fun `invalid path variable is validation failure`() {
        mvc.get("/v1/samples/2026-13") { with(user("gildo")) }.andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
            jsonPath("$.errors[0].field") { value("month") }
        }
    }

    @Test
    fun `missing authentication is unauthorized even for HTML clients`() {
        mvc.get("/v1/samples/2026-12") { accept = MediaType.TEXT_HTML }.andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `errors are documented with stable codes`() {
        mvc.get("/v3/api-docs").andExpect {
            jsonPath("$.components.schemas.ErrorCode.enum") { value(hasItem("VALIDATION_FAILED")) }
            jsonPath("$.components.schemas.ApiProblem.properties.code['\$ref']") {
                value("#/components/schemas/ErrorCode")
            }
            jsonPath("$.paths['/v1/samples'].post.responses.default.content['application/problem+json']") { exists() }
        }
    }

    @Test
    fun `reference month is documented as string`() {
        mvc.get("/v3/api-docs").andExpect {
            jsonPath("$.paths['/v1/samples/{month}']") { exists() }
            jsonPath("$.components.schemas.SampleResponse.properties.referenceMonth.type") { value("string") }
            jsonPath("$.components.schemas.SampleResponse.properties.amountCents.format") { value("int64") }
        }
    }

    data class SampleRequest(@field:NotBlank val description: String, @field:PositiveOrZero val amountCents: Long)

    data class SampleResponse(
        val amountCents: Long,
        val referenceMonth: YearMonth,
        val dueDate: LocalDate,
        val createdAt: Instant,
    )

    @RestController
    @RequestMapping("/samples")
    class SampleController {

        @GetMapping("/{month}")
        fun get(@PathVariable month: YearMonth): SampleResponse {
            if (month.monthValue == 1) {
                throw ApiException(ErrorCode.NOT_FOUND, "Nenhum exemplo neste mês.")
            }
            return SampleResponse(123456, month, month.atEndOfMonth(), Instant.parse("2026-12-13T17:00:00Z"))
        }

        @GetMapping("/boom")
        fun boom(): SampleResponse = throw IllegalStateException("segredo interno")

        @PostMapping
        fun create(@Valid @RequestBody request: SampleRequest): SampleRequest = request
    }
}

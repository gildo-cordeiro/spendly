package app.spendly.api.config

import app.spendly.api.error.ErrorCode
import io.swagger.v3.oas.models.Components
import io.swagger.v3.oas.models.OpenAPI
import io.swagger.v3.oas.models.info.Info
import io.swagger.v3.oas.models.media.ArraySchema
import io.swagger.v3.oas.models.media.Content
import io.swagger.v3.oas.models.media.IntegerSchema
import io.swagger.v3.oas.models.media.MediaType
import io.swagger.v3.oas.models.media.ObjectSchema
import io.swagger.v3.oas.models.media.Schema
import io.swagger.v3.oas.models.media.StringSchema
import io.swagger.v3.oas.models.responses.ApiResponse
import io.swagger.v3.oas.models.security.SecurityScheme
import java.time.YearMonth
import org.springdoc.core.customizers.OpenApiCustomizer
import org.springdoc.core.utils.SpringDocUtils
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration

private const val PROBLEM_SCHEMA = "ApiProblem"
private const val FIELD_VIOLATION_SCHEMA = "FieldViolation"
private const val ERROR_CODE_SCHEMA = "ErrorCode"

/** Metadados e convenções do contrato OpenAPI exportado para packages/api-contracts (ADR 0003). */
@Configuration
class OpenApiConfig {

    @Bean
    fun spendlyOpenApi(): OpenAPI =
        OpenAPI()
            .info(Info().title("Spendly API").version("v1"))
            .components(
                Components().addSecuritySchemes(
                    "bearerAuth",
                    SecurityScheme().type(SecurityScheme.Type.HTTP).scheme("bearer").bearerFormat("JWT"),
                ),
            )

    @Bean
    fun problemDetailsCustomizer(): OpenApiCustomizer = OpenApiCustomizer { openApi ->
        openApi.components
            .addSchemas(ERROR_CODE_SCHEMA, errorCodeSchema())
            .addSchemas(FIELD_VIOLATION_SCHEMA, fieldViolationSchema())
            .addSchemas(PROBLEM_SCHEMA, problemSchema())

        val problemResponse = ApiResponse()
            .description("Erro em Problem Details (RFC 9457)")
            .content(Content().addMediaType("application/problem+json", MediaType().schema(ref(PROBLEM_SCHEMA))))
        openApi.paths?.values
            ?.flatMap { it.readOperations() }
            ?.forEach { it.responses.addApiResponse("default", problemResponse) }
    }

    private fun errorCodeSchema(): Schema<String> = StringSchema().apply { enum = ErrorCode.entries.map { it.name } }

    private fun fieldViolationSchema(): Schema<*> =
        ObjectSchema()
            .addProperty("field", StringSchema().description("Campo inválido; nulo para erro do objeto todo"))
            .addProperty("message", StringSchema())
            .required(listOf("message"))

    private fun problemSchema(): Schema<*> =
        ObjectSchema()
            .addProperty("type", StringSchema().format("uri"))
            .addProperty("title", StringSchema())
            .addProperty("status", IntegerSchema())
            .addProperty("detail", StringSchema())
            .addProperty("instance", StringSchema().format("uri"))
            .addProperty("code", ref(ERROR_CODE_SCHEMA))
            .addProperty("errors", ArraySchema().items(ref(FIELD_VIOLATION_SCHEMA)))
            .required(listOf("type", "title", "status", "code"))

    private fun ref(name: String): Schema<Any> = Schema<Any>().`$ref`("#/components/schemas/$name")

    companion object {
        init {
            SpringDocUtils.getConfig().replaceWithSchema(
                YearMonth::class.java,
                StringSchema().pattern("^\\d{4}-(0[1-9]|1[0-2])$").example("2026-12"),
            )
        }
    }
}

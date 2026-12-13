package app.spendly.api.config;

import app.spendly.api.error.ErrorCode;
import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.media.ArraySchema;
import io.swagger.v3.oas.models.media.Content;
import io.swagger.v3.oas.models.media.IntegerSchema;
import io.swagger.v3.oas.models.media.MediaType;
import io.swagger.v3.oas.models.media.ObjectSchema;
import io.swagger.v3.oas.models.media.Schema;
import io.swagger.v3.oas.models.media.StringSchema;
import io.swagger.v3.oas.models.responses.ApiResponse;
import io.swagger.v3.oas.models.security.SecurityScheme;
import java.time.YearMonth;
import java.util.Arrays;
import java.util.List;
import org.springdoc.core.customizers.OpenApiCustomizer;
import org.springdoc.core.utils.SpringDocUtils;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/** Metadados e convenções do contrato OpenAPI exportado para packages/api-contracts (ADR 0003). */
@Configuration
public class OpenApiConfig {

  private static final String PROBLEM_SCHEMA = "ApiProblem";
  private static final String FIELD_VIOLATION_SCHEMA = "FieldViolation";
  private static final String ERROR_CODE_SCHEMA = "ErrorCode";

  static {
    SpringDocUtils.getConfig()
        .replaceWithSchema(
            YearMonth.class,
            new StringSchema().pattern("^\\d{4}-(0[1-9]|1[0-2])$").example("2026-12"));
  }

  @Bean
  OpenAPI spendlyOpenApi() {
    return new OpenAPI()
        .info(new Info().title("Spendly API").version("v1"))
        .components(new Components()
            .addSecuritySchemes("bearerAuth", new SecurityScheme()
                .type(SecurityScheme.Type.HTTP)
                .scheme("bearer")
                .bearerFormat("JWT")));
  }

  @Bean
  OpenApiCustomizer problemDetailsCustomizer() {
    return openApi -> {
      Components components = openApi.getComponents();
      components.addSchemas(ERROR_CODE_SCHEMA, errorCodeSchema());
      components.addSchemas(FIELD_VIOLATION_SCHEMA, fieldViolationSchema());
      components.addSchemas(PROBLEM_SCHEMA, problemSchema());

      ApiResponse problemResponse = new ApiResponse()
          .description("Erro em Problem Details (RFC 9457)")
          .content(new Content().addMediaType(
              "application/problem+json", new MediaType().schema(ref(PROBLEM_SCHEMA))));
      if (openApi.getPaths() != null) {
        openApi.getPaths().values().stream()
            .flatMap(path -> path.readOperations().stream())
            .forEach(operation -> operation.getResponses().addApiResponse("default", problemResponse));
      }
    };
  }

  private static Schema<String> errorCodeSchema() {
    StringSchema schema = new StringSchema();
    schema.setEnum(Arrays.stream(ErrorCode.values()).map(Enum::name).toList());
    return schema;
  }

  private static Schema<Object> fieldViolationSchema() {
    return new ObjectSchema()
        .addProperty("field", new StringSchema().description("Campo inválido; nulo para erro do objeto todo"))
        .addProperty("message", new StringSchema())
        .required(List.of("message"));
  }

  private static Schema<Object> problemSchema() {
    return new ObjectSchema()
        .addProperty("type", new StringSchema().format("uri"))
        .addProperty("title", new StringSchema())
        .addProperty("status", new IntegerSchema())
        .addProperty("detail", new StringSchema())
        .addProperty("instance", new StringSchema().format("uri"))
        .addProperty("code", ref(ERROR_CODE_SCHEMA))
        .addProperty("errors", new ArraySchema().items(ref(FIELD_VIOLATION_SCHEMA)))
        .required(List.of("type", "title", "status", "code"));
  }

  private static Schema<Object> ref(String name) {
    return new Schema<>().$ref("#/components/schemas/" + name);
  }
}

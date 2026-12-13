package app.spendly.api;

import static org.hamcrest.Matchers.hasItem;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import app.spendly.api.error.ApiException;
import app.spendly.api.error.ErrorCode;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.PositiveOrZero;
import java.time.Instant;
import java.time.LocalDate;
import java.time.YearMonth;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import({TestcontainersConfig.class, ApiConventionsTest.SampleController.class})
class ApiConventionsTest {

  @Autowired MockMvc mvc;

  @Test
  void businessEndpointsAreServedUnderV1() throws Exception {
    mvc.perform(get("/v1/samples/2026-12").with(user("gildo"))).andExpect(status().isOk());
    mvc.perform(get("/samples/2026-12").with(user("gildo"))).andExpect(status().isNotFound());
  }

  @Test
  void moneyIsIntegerCentsAndDatesAreIso8601() throws Exception {
    mvc.perform(get("/v1/samples/2026-12").with(user("gildo")))
        .andExpect(jsonPath("$.amountCents").value(123456))
        .andExpect(jsonPath("$.referenceMonth").value("2026-12"))
        .andExpect(jsonPath("$.dueDate").value("2026-12-31"))
        .andExpect(jsonPath("$.createdAt").value("2026-12-13T17:00:00Z"));
  }

  @Test
  void validationErrorsAreProblemDetailsWithFieldList() throws Exception {
    mvc.perform(post("/v1/samples")
            .with(user("gildo"))
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"description\":\" \",\"amountCents\":-1}"))
        .andExpect(status().isBadRequest())
        .andExpect(content().contentType(MediaType.APPLICATION_PROBLEM_JSON))
        .andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
        .andExpect(jsonPath("$.title").value("Dados inválidos"))
        .andExpect(jsonPath("$.type").value("urn:spendly:problem:validation-failed"))
        .andExpect(jsonPath("$.errors[*].field", hasItem("description")))
        .andExpect(jsonPath("$.errors[*].field", hasItem("amountCents")))
        .andExpect(jsonPath("$.errors[*].message", hasItem("não deve estar em branco")));
  }

  @Test
  void malformedBodyIsBadRequest() throws Exception {
    mvc.perform(post("/v1/samples")
            .with(user("gildo"))
            .contentType(MediaType.APPLICATION_JSON)
            .content("{"))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("BAD_REQUEST"));
  }

  @Test
  void businessErrorsKeepTheirCodeAndDetail() throws Exception {
    mvc.perform(get("/v1/samples/2026-01").with(user("gildo")))
        .andExpect(status().isNotFound())
        .andExpect(jsonPath("$.code").value("NOT_FOUND"))
        .andExpect(jsonPath("$.detail").value("Nenhum exemplo neste mês."));
  }

  @Test
  void unexpectedErrorsHideInternalDetails() throws Exception {
    mvc.perform(get("/v1/samples/boom").with(user("gildo")))
        .andExpect(status().isInternalServerError())
        .andExpect(jsonPath("$.code").value("INTERNAL_ERROR"))
        .andExpect(jsonPath("$.detail").value(ErrorCode.INTERNAL_ERROR.defaultDetail()));
  }

  @Test
  void wrongMethodIsProblemDetails() throws Exception {
    mvc.perform(post("/v1/samples/2026-12").with(user("gildo")))
        .andExpect(status().isMethodNotAllowed())
        .andExpect(jsonPath("$.code").value("METHOD_NOT_ALLOWED"));
  }

  @Test
  void missingAuthenticationIsProblemDetails() throws Exception {
    mvc.perform(get("/v1/samples/2026-12"))
        .andExpect(status().isUnauthorized())
        .andExpect(content().contentType(MediaType.APPLICATION_PROBLEM_JSON))
        .andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
  }

  @Test
  void invalidPathVariableIsValidationFailure() throws Exception {
    mvc.perform(get("/v1/samples/2026-13").with(user("gildo")))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
        .andExpect(jsonPath("$.errors[0].field").value("month"));
  }

  @Test
  void missingAuthenticationIsUnauthorizedEvenForHtmlClients() throws Exception {
    mvc.perform(get("/v1/samples/2026-12").accept(MediaType.TEXT_HTML))
        .andExpect(status().isUnauthorized());
  }

  @Test
  void errorsAreDocumentedWithStableCodes() throws Exception {
    mvc.perform(get("/v3/api-docs"))
        .andExpect(jsonPath("$.components.schemas.ErrorCode.enum", hasItem("VALIDATION_FAILED")))
        .andExpect(jsonPath("$.components.schemas.ApiProblem.properties.code['$ref']")
            .value("#/components/schemas/ErrorCode"))
        .andExpect(jsonPath("$.paths['/v1/samples'].post.responses.default.content['application/problem+json']")
            .exists());
  }

  @Test
  void referenceMonthIsDocumentedAsString() throws Exception {
    mvc.perform(get("/v3/api-docs"))
        .andExpect(jsonPath("$.paths['/v1/samples/{month}']").exists())
        .andExpect(jsonPath("$.components.schemas.SampleResponse.properties.referenceMonth.type").value("string"))
        .andExpect(jsonPath("$.components.schemas.SampleResponse.properties.amountCents.format").value("int64"));
  }

  record SampleRequest(@NotBlank String description, @PositiveOrZero long amountCents) {}

  record SampleResponse(long amountCents, YearMonth referenceMonth, LocalDate dueDate, Instant createdAt) {}

  @RestController
  @RequestMapping("/samples")
  static class SampleController {

    @GetMapping("/{month}")
    SampleResponse get(@PathVariable YearMonth month) {
      if (month.getMonthValue() == 1) {
        throw new ApiException(ErrorCode.NOT_FOUND, "Nenhum exemplo neste mês.");
      }
      return new SampleResponse(
          123456, month, month.atEndOfMonth(), Instant.parse("2026-12-13T17:00:00Z"));
    }

    @GetMapping("/boom")
    SampleResponse boom() {
      throw new IllegalStateException("segredo interno");
    }

    @PostMapping
    SampleRequest create(@Valid @RequestBody SampleRequest request) {
      return request;
    }
  }
}

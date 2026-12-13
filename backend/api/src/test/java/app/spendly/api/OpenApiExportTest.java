package app.spendly.api;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

/**
 * Exporta o contrato OpenAPI gerado pela API para packages/api-contracts.
 * O CI falha se o arquivo commitado estiver diferente do gerado
 * (ver packages/api-contracts/README.md).
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig.class)
class OpenApiExportTest {

  private static final Path CONTRACT = Path.of("../../packages/api-contracts/openapi.yaml");

  @Autowired MockMvc mvc;

  @Test
  void exportOpenApiContract() throws Exception {
    String yaml =
        mvc.perform(get("/v3/api-docs.yaml"))
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString(StandardCharsets.UTF_8);
    Files.createDirectories(CONTRACT.getParent());
    Files.writeString(CONTRACT, yaml, StandardCharsets.UTF_8);
  }
}

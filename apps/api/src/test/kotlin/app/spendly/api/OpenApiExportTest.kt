package app.spendly.api

import java.nio.file.Files
import java.nio.file.Path
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get

private val CONTRACT = Path.of("../../packages/api-contracts/openapi.yaml")

/**
 * Exporta o contrato OpenAPI gerado pela API para packages/api-contracts.
 * O CI falha se o arquivo commitado estiver diferente do gerado
 * (ver packages/api-contracts/README.md).
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class OpenApiExportTest(@Autowired private val mvc: MockMvc) {

    @Test
    fun `export OpenAPI contract`() {
        val yaml = mvc.get("/v3/api-docs.yaml")
            .andExpect { status { isOk() } }
            .andReturn()
            .response
            .getContentAsString(Charsets.UTF_8)
        Files.createDirectories(CONTRACT.parent)
        Files.writeString(CONTRACT, yaml, Charsets.UTF_8)
    }
}

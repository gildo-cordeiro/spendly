package app.spendly.api.reference

import java.nio.file.Files
import java.nio.file.Path
import kotlin.io.path.extension
import kotlin.io.path.name
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class NoFloatingPointMoneyTest {

    private fun filesUnder(root: String, extension: String): List<Path> =
        Files.walk(Path.of(root)).use { stream -> stream.filter { it.extension == extension }.toList() }

    private fun offending(files: List<Path>, pattern: Regex, ignoring: Regex? = null): List<String> =
        files.flatMap { file ->
            Files.readAllLines(file).withIndex()
                .filter { (_, line) -> pattern.containsMatchIn(line) && (ignoring == null || !ignoring.containsMatchIn(line)) }
                .map { (index, line) -> "${file.name}:${index + 1}: ${line.trim()}" }
        }

    @Test
    fun `codigo da API nao usa Double nem Float`() {
        val floating = Regex("""\b(Double|Float)\b|\.toDouble\(|\.toFloat\(|\d\.\d+[fF]\b""")

        assertThat(offending(filesUnder("src/main/kotlin", "kt"), floating)).isEmpty()
    }

    @Test
    fun `colunas do banco guardam dinheiro em inteiro, sem ponto flutuante nem numeric`() {
        val floating = Regex("""(?i)\b(double precision|float\d*|real|numeric|decimal)\b""")
        val rateColumn = Regex("""daily_rate""")

        assertThat(offending(filesUnder("src/main/resources/db/migration", "sql"), floating, rateColumn)).isEmpty()
    }

    @Test
    fun `contrato OpenAPI nao tem numero fracionario`() {
        val contract = Path.of("../../packages/api-contracts/openapi.yaml")
        val fractional = Regex("""format:\s*(double|float)|type:\s*number\b""")

        assertThat(offending(listOf(contract), fractional)).isEmpty()
    }
}

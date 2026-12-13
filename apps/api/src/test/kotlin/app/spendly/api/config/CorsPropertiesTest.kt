package app.spendly.api.config

import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.Test

class CorsPropertiesTest {

    @Test
    fun `trims and drops blank entries`() {
        val props = CorsProperties(listOf(" https://spendly-web.pages.dev ", "", "http://localhost:5173"))

        assertThat(props.allowedOrigins).containsExactly("https://spendly-web.pages.dev", "http://localhost:5173")
    }

    @Test
    fun `accepts origins separated by space`() {
        val props = CorsProperties(listOf("https://spendly-web.pages.dev https://spendly.example"))

        assertThat(props.allowedOrigins).containsExactly("https://spendly-web.pages.dev", "https://spendly.example")
    }

    @Test
    fun `rejects empty or missing list`() {
        assertThatThrownBy { CorsProperties(null) }.isInstanceOf(IllegalArgumentException::class.java)
        assertThatThrownBy { CorsProperties(listOf(" ")) }.isInstanceOf(IllegalArgumentException::class.java)
    }

    @Test
    fun `rejects unresolved placeholder`() {
        assertThatThrownBy { CorsProperties(listOf("\${CORS_ALLOWED_ORIGINS}")) }
            .isInstanceOf(IllegalArgumentException::class.java)
            .hasMessageContaining("não definida")
    }

    @Test
    fun `rejects wildcard`() {
        assertThatThrownBy { CorsProperties(listOf("*")) }.isInstanceOf(IllegalArgumentException::class.java)
        assertThatThrownBy { CorsProperties(listOf("https://*.pages.dev")) }
            .isInstanceOf(IllegalArgumentException::class.java)
    }

    @Test
    fun `rejects origin without scheme or with trailing slash`() {
        assertThatThrownBy { CorsProperties(listOf("spendly-web.pages.dev")) }
            .isInstanceOf(IllegalArgumentException::class.java)
        assertThatThrownBy { CorsProperties(listOf("https://spendly-web.pages.dev/")) }
            .isInstanceOf(IllegalArgumentException::class.java)
    }
}

package app.spendly.api.auth

import app.spendly.api.auth.token.TokenProperties
import java.time.Duration
import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.Test

private val TTL = Duration.ofMinutes(15)

class TokenPropertiesTest {

    @Test
    fun `accepts Base64 secret with at least 32 bytes`() {
        val properties = TokenProperties("a".repeat(43) + "=", "spendly-api", TTL, TTL)

        assertThat(properties.jwtKey()).hasSizeGreaterThanOrEqualTo(32)
        assertThat(properties.toString()).doesNotContain("aaaa")
    }

    @Test
    fun `rejects missing, short or invalid secret`() {
        assertThatThrownBy { TokenProperties(null, "spendly-api", TTL, TTL) }.hasMessageContaining("JWT_SECRET")
        assertThatThrownBy { TokenProperties("\${JWT_SECRET}", "spendly-api", TTL, TTL) }
            .hasMessageContaining("JWT_SECRET")
        assertThatThrownBy { TokenProperties("c2VjcmV0bw==", "spendly-api", TTL, TTL) }
            .hasMessageContaining("32 bytes")
        assertThatThrownBy { TokenProperties("não é base64!", "spendly-api", TTL, TTL) }
            .hasMessageContaining("Base64")
    }
}

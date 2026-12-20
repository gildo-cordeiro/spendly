package app.spendly.api.auth.token

import java.time.Duration
import java.util.Base64
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue

private const val MIN_SECRET_BYTES = 32

@ConfigurationProperties(prefix = "spendly.auth.tokens")
class TokenProperties(
    jwtSecret: String?,
    @DefaultValue("spendly-api") val issuer: String,
    @DefaultValue("15m") val accessTokenTtl: Duration,
    @DefaultValue("30d") val refreshTokenTtl: Duration,
) {
    private val key: ByteArray = decode(jwtSecret)

    fun jwtKey(): ByteArray = key.copyOf()

    override fun toString() = "TokenProperties[issuer=$issuer]"

    private fun decode(secret: String?): ByteArray {
        require(!secret.isNullOrBlank() && !secret.startsWith("\${")) { "JWT_SECRET não definida." }
        val key = try {
            Base64.getDecoder().decode(secret.trim())
        } catch (_: IllegalArgumentException) {
            throw IllegalArgumentException("JWT_SECRET precisa estar em Base64 (gere com: openssl rand -base64 48).")
        }
        require(key.size >= MIN_SECRET_BYTES) {
            "JWT_SECRET precisa de pelo menos 32 bytes (gere com: openssl rand -base64 48)."
        }
        return key
    }
}

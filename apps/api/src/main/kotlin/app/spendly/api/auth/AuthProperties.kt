package app.spendly.api.auth

import java.net.URI
import java.time.Duration
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue

@ConfigurationProperties(prefix = "spendly.auth")
class AuthProperties(
    emailVerificationUrl: URI?,
    @DefaultValue("24h") val emailVerificationTtl: Duration,
    @DefaultValue("1m") val emailVerificationResendCooldown: Duration,
) {
    val emailVerificationUrl: URI = requireNotNull(emailVerificationUrl?.takeIf { it.isAbsolute }) {
        "spendly.auth.email-verification-url precisa ser uma URL absoluta."
    }
}

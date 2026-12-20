package app.spendly.api.auth.token

import java.net.URI
import java.time.Duration
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue

@ConfigurationProperties(prefix = "spendly.auth")
class AuthProperties(
    emailVerificationUrl: URI?,
    passwordResetUrl: URI?,
    @DefaultValue("24h") val emailVerificationTtl: Duration,
    @DefaultValue("1m") val emailVerificationResendCooldown: Duration,
    @DefaultValue("1h") val passwordResetTtl: Duration,
    @DefaultValue("1m") val passwordResetCooldown: Duration,
) {
    val emailVerificationUrl: URI = requireNotNull(emailVerificationUrl?.takeIf { it.isAbsolute }) {
        "spendly.auth.email-verification-url precisa ser uma URL absoluta."
    }
    val passwordResetUrl: URI = requireNotNull(passwordResetUrl?.takeIf { it.isAbsolute }) {
        "spendly.auth.password-reset-url precisa ser uma URL absoluta."
    }
}

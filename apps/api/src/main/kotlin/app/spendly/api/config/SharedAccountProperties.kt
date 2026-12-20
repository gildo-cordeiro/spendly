package app.spendly.api.config

import java.net.URI
import java.time.Duration
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.EnableConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue
import org.springframework.context.annotation.Configuration

@ConfigurationProperties(prefix = "spendly.shared-account")
class SharedAccountProperties(
    invitationUrl: URI?,
    @DefaultValue("7d") val invitationTtl: Duration,
    @DefaultValue("1m") val invitationCooldown: Duration,
) {
    val invitationUrl: URI = requireNotNull(invitationUrl?.takeIf { it.isAbsolute }) {
        "spendly.shared-account.invitation-url precisa ser uma URL absoluta."
    }
}

@Configuration
@EnableConfigurationProperties(SharedAccountProperties::class)
internal class SharedAccountConfig

package app.spendly.api.email

import java.net.URI
import java.time.Duration
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue

@ConfigurationProperties(prefix = "spendly.email.brevo")
class BrevoProperties(
    apiKey: String?,
    senderEmail: String?,
    @DefaultValue("Spendly") val senderName: String,
    @DefaultValue("https://api.brevo.com") val baseUrl: URI,
    @DefaultValue("10s") val timeout: Duration,
) {
    val apiKey: String? = apiKey?.trim()?.takeIf { it.isNotEmpty() }
    val senderEmail: String? = senderEmail?.trim()?.takeIf { it.isNotEmpty() }

    val enabled: Boolean get() = apiKey != null

    init {
        require(this.apiKey == null || this.senderEmail != null) {
            "BREVO_SENDER_EMAIL é obrigatória quando BREVO_API_KEY está definida."
        }
    }
}

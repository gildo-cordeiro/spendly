package app.spendly.api.notification.push

import java.net.URI
import java.time.Duration
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue

@ConfigurationProperties(prefix = "spendly.push.fcm")
class FcmProperties(
    projectId: String?,
    @DefaultValue("https://fcm.googleapis.com") val baseUrl: URI,
    @DefaultValue("5s") val timeout: Duration,
) {
    val projectId: String? = projectId?.trim()?.takeIf { it.isNotEmpty() }
}

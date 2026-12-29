package app.spendly.api.auth.ratelimit

import java.time.Duration
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue

@ConfigurationProperties("spendly.auth.rate-limit")
data class RateLimitProperties(
    @DefaultValue("20") val loginLimit: Int,
    @DefaultValue("15m") val loginWindow: Duration,
    @DefaultValue("5") val registerLimit: Int,
    @DefaultValue("1h") val registerWindow: Duration,
    @DefaultValue("5") val emailLimit: Int,
    @DefaultValue("1h") val emailWindow: Duration,
    val proxySecret: String? = null,
)

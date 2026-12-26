package app.spendly.api.goal.interest

import java.net.URI
import java.time.Duration
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue

@ConfigurationProperties(prefix = "spendly.cdi")
class CdiRateProperties(
    @DefaultValue("https://api.bcb.gov.br") val baseUrl: URI,
    @DefaultValue("3s") val timeout: Duration,
    @DefaultValue("6h") val refreshInterval: Duration,
    @DefaultValue("10m") val retryInterval: Duration,
)

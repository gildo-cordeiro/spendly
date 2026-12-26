package app.spendly.api.job

import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue

@ConfigurationProperties("spendly.jobs")
data class JobProperties(
    @DefaultValue("gildo-cordeiro/spendly") val githubRepository: String,
    @DefaultValue("spendly-api-jobs") val audience: String,
    @DefaultValue("reserve-yield.yml") val workflow: String,
)

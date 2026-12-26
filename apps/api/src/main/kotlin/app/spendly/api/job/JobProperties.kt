package app.spendly.api.job

import org.springframework.boot.context.properties.ConfigurationProperties

@ConfigurationProperties("spendly.jobs")
data class JobProperties(val token: String? = null) {

    override fun toString() = "JobProperties[token=***]"
}

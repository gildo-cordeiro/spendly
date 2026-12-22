package app.spendly.api.oauth

import java.net.URI
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue

@ConfigurationProperties(prefix = "spendly.mcp")
class OAuthProperties(
    publicBaseUrl: URI?,
    consentUrl: URI?,
    @DefaultValue("claude.ai", "claude.com", "chatgpt.com") val allowedRedirectHosts: Set<String>,
) {
    val publicBaseUrl: URI = requireNotNull(publicBaseUrl?.takeIf { it.isAbsolute }) {
        "spendly.mcp.public-base-url precisa ser uma URL absoluta."
    }

    val consentUrl: URI? = consentUrl?.takeIf { it.isAbsolute }

    fun url(path: String): String = publicBaseUrl.toString().trimEnd('/') + path
}

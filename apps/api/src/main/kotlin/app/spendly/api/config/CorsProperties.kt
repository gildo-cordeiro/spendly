package app.spendly.api.config

import org.springframework.boot.context.properties.ConfigurationProperties

private val WHITESPACE = Regex("\\s+")

/**
 * Aceita origens separadas por espaço além de vírgula porque o deploy do Cloud Run usa a
 * vírgula como separador de variáveis.
 */
@ConfigurationProperties(prefix = "spendly.cors")
class CorsProperties(allowedOrigins: List<String>?) {

    val allowedOrigins: List<String> = allowedOrigins.orEmpty()
        .flatMap { it.trim().split(WHITESPACE) }
        .filter { it.isNotEmpty() }

    init {
        require(this.allowedOrigins.isNotEmpty()) { "CORS_ALLOWED_ORIGINS vazia: defina ao menos uma origem da web." }
        for (origin in this.allowedOrigins) {
            require(!origin.startsWith("\${")) { "CORS_ALLOWED_ORIGINS não definida." }
            require('*' !in origin) { "spendly.cors.allowed-origins não aceita curinga: $origin" }
            require(origin.startsWith("http://") || origin.startsWith("https://")) {
                "spendly.cors.allowed-origins precisa de http:// ou https://: $origin"
            }
            require(!origin.endsWith("/")) { "spendly.cors.allowed-origins não pode terminar com '/': $origin" }
        }
    }
}

package app.spendly.api.job

import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.security.oauth2.jwt.JwtDecoder
import org.springframework.security.oauth2.jwt.JwtException
import org.springframework.security.oauth2.jwt.JwtValidators
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder

internal const val GITHUB_OIDC_ISSUER = "https://token.actions.githubusercontent.com"
private const val GITHUB_OIDC_JWKS = "$GITHUB_OIDC_ISSUER/.well-known/jwks"

fun interface JobAuthorizer {

    fun isAllowed(bearerToken: String?, workflow: String): Boolean
}

/**
 * Aceita só o token OIDC que o GitHub Actions emite para o workflow da tarefa pedida, neste repositório, na `main`:
 * assina com as chaves públicas do GitHub, então não há segredo para cadastrar nem para vazar.
 */
class GithubOidcJobAuthorizer(
    private val decoder: JwtDecoder,
    private val properties: JobProperties,
) : JobAuthorizer {

    override fun isAllowed(bearerToken: String?, workflow: String): Boolean {
        if (bearerToken.isNullOrBlank()) return false
        return try {
            matches(decoder.decode(bearerToken), workflow)
        } catch (_: JwtException) {
            false
        }
    }

    private fun matches(jwt: Jwt, workflow: String): Boolean {
        val workflowRef = "${properties.githubRepository}/.github/workflows/$workflow@refs/heads/main"
        return properties.audience in jwt.audience.orEmpty() &&
            jwt.getClaimAsString("repository") == properties.githubRepository &&
            jwt.getClaimAsString("job_workflow_ref") == workflowRef
    }
}

@Configuration(proxyBeanMethods = false)
class JobConfig {

    @Bean
    fun jobAuthorizer(properties: JobProperties): JobAuthorizer {
        val decoder = NimbusJwtDecoder.withJwkSetUri(GITHUB_OIDC_JWKS).build()
        decoder.setJwtValidator(JwtValidators.createDefaultWithIssuer(GITHUB_OIDC_ISSUER))
        return GithubOidcJobAuthorizer(decoder, properties)
    }
}

package app.spendly.api.job

import com.nimbusds.jose.JWSAlgorithm
import com.nimbusds.jose.JWSHeader
import com.nimbusds.jose.crypto.RSASSASigner
import com.nimbusds.jose.jwk.RSAKey
import com.nimbusds.jose.jwk.gen.RSAKeyGenerator
import com.nimbusds.jwt.JWTClaimsSet
import com.nimbusds.jwt.SignedJWT
import java.time.Instant
import java.util.Date
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.security.oauth2.jwt.JwtValidators
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder

class GithubOidcJobAuthorizerTest {

    private val key: RSAKey = RSAKeyGenerator(2048).keyID("teste").generate()
    private val properties = JobProperties("gildo-cordeiro/spendly", "spendly-api-jobs", "reserve-yield.yml")
    private val authorizer = GithubOidcJobAuthorizer(
        NimbusJwtDecoder.withPublicKey(key.toRSAPublicKey()).build().apply {
            setJwtValidator(JwtValidators.createDefaultWithIssuer(GITHUB_OIDC_ISSUER))
        },
        properties,
    )

    private fun token(
        issuer: String = GITHUB_OIDC_ISSUER,
        audience: String = "spendly-api-jobs",
        repository: String = "gildo-cordeiro/spendly",
        workflowRef: String = "gildo-cordeiro/spendly/.github/workflows/reserve-yield.yml@refs/heads/main",
        expiresAt: Instant = Instant.now().plusSeconds(300),
    ): String {
        val claims = JWTClaimsSet.Builder()
            .issuer(issuer)
            .audience(audience)
            .claim("repository", repository)
            .claim("job_workflow_ref", workflowRef)
            .expirationTime(Date.from(expiresAt))
            .build()
        val jwt = SignedJWT(JWSHeader.Builder(JWSAlgorithm.RS256).keyID(key.keyID).build(), claims)
        jwt.sign(RSASSASigner(key))
        return jwt.serialize()
    }

    @Test
    fun `aceita o token do workflow deste repositorio na main`() {
        assertThat(authorizer.isAllowed(token())).isTrue()
    }

    @Test
    fun `recusa outro repositorio, outro workflow, outra branch, outra audiencia, outro emissor e token vencido`() {
        assertThat(authorizer.isAllowed(token(repository = "outro/spendly"))).isFalse()
        assertThat(
            authorizer.isAllowed(token(workflowRef = "gildo-cordeiro/spendly/.github/workflows/outro.yml@refs/heads/main")),
        ).isFalse()
        assertThat(
            authorizer.isAllowed(
                token(workflowRef = "gildo-cordeiro/spendly/.github/workflows/reserve-yield.yml@refs/heads/feature"),
            ),
        ).isFalse()
        assertThat(authorizer.isAllowed(token(audience = "outra"))).isFalse()
        assertThat(authorizer.isAllowed(token(issuer = "https://example.com"))).isFalse()
        assertThat(authorizer.isAllowed(token(expiresAt = Instant.now().minusSeconds(600)))).isFalse()
    }

    @Test
    fun `recusa token ausente, vazio ou com assinatura de outra chave`() {
        val otherKey = RSAKeyGenerator(2048).keyID("teste").generate()
        val forged = SignedJWT(
            JWSHeader.Builder(JWSAlgorithm.RS256).keyID("teste").build(),
            JWTClaimsSet.Builder().issuer(GITHUB_OIDC_ISSUER).audience("spendly-api-jobs")
                .claim("repository", "gildo-cordeiro/spendly")
                .claim("job_workflow_ref", "gildo-cordeiro/spendly/.github/workflows/reserve-yield.yml@refs/heads/main")
                .expirationTime(Date.from(Instant.now().plusSeconds(300))).build(),
        ).apply { sign(RSASSASigner(otherKey)) }.serialize()

        assertThat(authorizer.isAllowed(null)).isFalse()
        assertThat(authorizer.isAllowed("")).isFalse()
        assertThat(authorizer.isAllowed("lixo")).isFalse()
        assertThat(authorizer.isAllowed(forged)).isFalse()
    }
}

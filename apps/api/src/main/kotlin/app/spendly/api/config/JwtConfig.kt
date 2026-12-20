package app.spendly.api.config

import app.spendly.api.auth.token.TokenProperties
import com.nimbusds.jose.jwk.source.ImmutableSecret
import javax.crypto.SecretKey
import javax.crypto.spec.SecretKeySpec
import org.springframework.boot.context.properties.EnableConfigurationProperties
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator
import org.springframework.security.oauth2.jose.jws.MacAlgorithm
import org.springframework.security.oauth2.jwt.JwtDecoder
import org.springframework.security.oauth2.jwt.JwtEncoder
import org.springframework.security.oauth2.jwt.JwtValidators
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder

@Configuration
@EnableConfigurationProperties(TokenProperties::class)
class JwtConfig {

    @Bean
    fun jwtEncoder(properties: TokenProperties): JwtEncoder = NimbusJwtEncoder(ImmutableSecret(properties.secretKey()))

    @Bean
    fun jwtDecoder(properties: TokenProperties): JwtDecoder =
        NimbusJwtDecoder.withSecretKey(properties.secretKey())
            .macAlgorithm(MacAlgorithm.HS256)
            .build()
            .apply { setJwtValidator(DelegatingOAuth2TokenValidator(JwtValidators.createDefaultWithIssuer(properties.issuer))) }

    private fun TokenProperties.secretKey(): SecretKey = SecretKeySpec(jwtKey(), "HmacSHA256")
}

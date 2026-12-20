package app.spendly.api.auth.token

import java.time.Instant
import java.util.UUID
import org.springframework.security.oauth2.jose.jws.MacAlgorithm
import org.springframework.security.oauth2.jwt.JwsHeader
import org.springframework.security.oauth2.jwt.JwtClaimsSet
import org.springframework.security.oauth2.jwt.JwtEncoder
import org.springframework.security.oauth2.jwt.JwtEncoderParameters
import org.springframework.stereotype.Component

internal const val SESSION_CLAIM = "sid"

internal data class IssuedAccessToken(val value: String, val expiresAt: Instant)

@Component
internal class AccessTokenIssuer(private val encoder: JwtEncoder, private val properties: TokenProperties) {

    fun issue(userId: UUID, sessionId: UUID, now: Instant): IssuedAccessToken {
        val expiresAt = now.plus(properties.accessTokenTtl)
        val claims = JwtClaimsSet.builder()
            .issuer(properties.issuer)
            .subject(userId.toString())
            .issuedAt(now)
            .expiresAt(expiresAt)
            .claim(SESSION_CLAIM, sessionId.toString())
            .build()
        val header = JwsHeader.with(MacAlgorithm.HS256).build()
        return IssuedAccessToken(encoder.encode(JwtEncoderParameters.from(header, claims)).tokenValue, expiresAt)
    }
}

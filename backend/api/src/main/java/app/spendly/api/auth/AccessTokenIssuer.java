package app.spendly.api.auth;

import java.time.Instant;
import java.util.UUID;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Component;

@Component
class AccessTokenIssuer {

  static final String SESSION_CLAIM = "sid";

  private final JwtEncoder encoder;
  private final TokenProperties properties;

  AccessTokenIssuer(JwtEncoder encoder, TokenProperties properties) {
    this.encoder = encoder;
    this.properties = properties;
  }

  IssuedAccessToken issue(UUID userId, UUID sessionId, Instant now) {
    Instant expiresAt = now.plus(properties.accessTokenTtl());
    JwtClaimsSet claims = JwtClaimsSet.builder()
        .issuer(properties.issuer())
        .subject(userId.toString())
        .issuedAt(now)
        .expiresAt(expiresAt)
        .claim(SESSION_CLAIM, sessionId.toString())
        .build();
    String token = encoder.encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims))
        .getTokenValue();
    return new IssuedAccessToken(token, expiresAt);
  }

  record IssuedAccessToken(String value, Instant expiresAt) {}
}

package app.spendly.api.auth;

import java.time.Duration;
import java.util.Base64;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;

@ConfigurationProperties(prefix = "spendly.auth.tokens")
public record TokenProperties(
    String jwtSecret,
    @DefaultValue("spendly-api") String issuer,
    @DefaultValue("15m") Duration accessTokenTtl,
    @DefaultValue("30d") Duration refreshTokenTtl) {

  private static final int MIN_SECRET_BYTES = 32;

  public TokenProperties {
    if (jwtSecret == null || jwtSecret.isBlank() || jwtSecret.startsWith("${")) {
      throw new IllegalArgumentException("JWT_SECRET não definida.");
    }
    byte[] key;
    try {
      key = Base64.getDecoder().decode(jwtSecret.strip());
    } catch (IllegalArgumentException e) {
      throw new IllegalArgumentException("JWT_SECRET precisa estar em Base64 (gere com: openssl rand -base64 48).");
    }
    if (key.length < MIN_SECRET_BYTES) {
      throw new IllegalArgumentException("JWT_SECRET precisa de pelo menos 32 bytes (gere com: openssl rand -base64 48).");
    }
  }

  public byte[] jwtKey() {
    return Base64.getDecoder().decode(jwtSecret.strip());
  }

  @Override
  public String toString() {
    return "TokenProperties[issuer=" + issuer + "]";
  }
}

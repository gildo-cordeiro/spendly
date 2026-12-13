package app.spendly.api.auth;

import java.net.URI;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;

@ConfigurationProperties(prefix = "spendly.auth")
public record AuthProperties(
    URI emailVerificationUrl,
    @DefaultValue("24h") Duration emailVerificationTtl,
    @DefaultValue("1m") Duration emailVerificationResendCooldown) {

  public AuthProperties {
    if (emailVerificationUrl == null || !emailVerificationUrl.isAbsolute()) {
      throw new IllegalArgumentException("spendly.auth.email-verification-url precisa ser uma URL absoluta.");
    }
  }
}

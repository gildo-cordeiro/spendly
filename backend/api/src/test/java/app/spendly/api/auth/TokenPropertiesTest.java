package app.spendly.api.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Duration;
import org.junit.jupiter.api.Test;

class TokenPropertiesTest {

  private static final Duration TTL = Duration.ofMinutes(15);

  @Test
  void acceptsBase64SecretWithAtLeast32Bytes() {
    TokenProperties properties = new TokenProperties("a".repeat(43) + "=", "spendly-api", TTL, TTL);

    assertThat(properties.jwtKey()).hasSizeGreaterThanOrEqualTo(32);
    assertThat(properties.toString()).doesNotContain("aaaa");
  }

  @Test
  void rejectsMissingShortOrInvalidSecret() {
    assertThatThrownBy(() -> new TokenProperties(null, "spendly-api", TTL, TTL)).hasMessageContaining("JWT_SECRET");
    assertThatThrownBy(() -> new TokenProperties("${JWT_SECRET}", "spendly-api", TTL, TTL))
        .hasMessageContaining("JWT_SECRET");
    assertThatThrownBy(() -> new TokenProperties("c2VjcmV0bw==", "spendly-api", TTL, TTL))
        .hasMessageContaining("32 bytes");
    assertThatThrownBy(() -> new TokenProperties("não é base64!", "spendly-api", TTL, TTL))
        .hasMessageContaining("Base64");
  }
}

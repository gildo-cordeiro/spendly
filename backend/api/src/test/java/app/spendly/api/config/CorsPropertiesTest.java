package app.spendly.api.config;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.List;
import org.junit.jupiter.api.Test;

class CorsPropertiesTest {

  @Test
  void trimsAndDropsBlankEntries() {
    var props = new CorsProperties(List.of(" https://spendly-web.pages.dev ", "", "http://localhost:5173"));
    assertThat(props.allowedOrigins())
        .containsExactly("https://spendly-web.pages.dev", "http://localhost:5173");
  }

  @Test
  void acceptsOriginsSeparatedBySpace() {
    var props = new CorsProperties(List.of("https://spendly-web.pages.dev https://spendly.example"));
    assertThat(props.allowedOrigins())
        .containsExactly("https://spendly-web.pages.dev", "https://spendly.example");
  }

  @Test
  void rejectsEmptyOrMissingList() {
    assertThatThrownBy(() -> new CorsProperties(null)).isInstanceOf(IllegalArgumentException.class);
    assertThatThrownBy(() -> new CorsProperties(List.of(" ")))
        .isInstanceOf(IllegalArgumentException.class);
  }

  @Test
  void rejectsUnresolvedPlaceholder() {
    assertThatThrownBy(() -> new CorsProperties(List.of("${CORS_ALLOWED_ORIGINS}")))
        .isInstanceOf(IllegalArgumentException.class)
        .hasMessageContaining("não definida");
  }

  @Test
  void rejectsWildcard() {
    assertThatThrownBy(() -> new CorsProperties(List.of("*")))
        .isInstanceOf(IllegalArgumentException.class);
    assertThatThrownBy(() -> new CorsProperties(List.of("https://*.pages.dev")))
        .isInstanceOf(IllegalArgumentException.class);
  }

  @Test
  void rejectsOriginWithoutSchemeOrWithTrailingSlash() {
    assertThatThrownBy(() -> new CorsProperties(List.of("spendly-web.pages.dev")))
        .isInstanceOf(IllegalArgumentException.class);
    assertThatThrownBy(() -> new CorsProperties(List.of("https://spendly-web.pages.dev/")))
        .isInstanceOf(IllegalArgumentException.class);
  }
}

package app.spendly.api.config;

import java.util.Arrays;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Aceita origens separadas por espaço além de vírgula porque o deploy do Cloud Run usa a
 * vírgula como separador de variáveis.
 */
@ConfigurationProperties(prefix = "spendly.cors")
public record CorsProperties(List<String> allowedOrigins) {

  public CorsProperties {
    allowedOrigins =
        allowedOrigins == null
            ? List.of()
            : allowedOrigins.stream()
                .flatMap(entry -> Arrays.stream(entry.strip().split("\\s+")))
                .filter(o -> !o.isEmpty())
                .toList();
    if (allowedOrigins.isEmpty()) {
      throw new IllegalArgumentException(
          "CORS_ALLOWED_ORIGINS vazia: defina ao menos uma origem da web.");
    }
    for (String origin : allowedOrigins) {
      if (origin.startsWith("${")) {
        throw new IllegalArgumentException("CORS_ALLOWED_ORIGINS não definida.");
      }
      if (origin.contains("*")) {
        throw new IllegalArgumentException(
            "spendly.cors.allowed-origins não aceita curinga: " + origin);
      }
      if (!origin.startsWith("http://") && !origin.startsWith("https://")) {
        throw new IllegalArgumentException(
            "spendly.cors.allowed-origins precisa de http:// ou https://: " + origin);
      }
      if (origin.endsWith("/")) {
        throw new IllegalArgumentException(
            "spendly.cors.allowed-origins não pode terminar com '/': " + origin);
      }
    }
  }
}

package app.spendly.api.config;

import app.spendly.api.auth.AuthProperties;
import jakarta.servlet.http.HttpServletResponse;
import java.time.Duration;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Stream;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.server.resource.web.BearerTokenResolver;
import org.springframework.security.oauth2.server.resource.web.DefaultBearerTokenResolver;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.servlet.util.matcher.PathPatternRequestMatcher;
import org.springframework.security.web.util.matcher.OrRequestMatcher;
import org.springframework.security.web.util.matcher.RequestMatcher;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.servlet.HandlerExceptionResolver;

/** API stateless: tudo exige autenticação, exceto health, documentação e os endpoints públicos de auth. */
@Configuration
@EnableConfigurationProperties({CorsProperties.class, AuthProperties.class})
public class SecurityConfig {

  private static final String[] PUBLIC_AUTH_ROUTES = {
    "/v1/auth/register",
    "/v1/auth/email-verification/*",
    "/v1/auth/login",
    "/v1/auth/refresh",
    "/v1/auth/logout"
  };

  @Bean
  SecurityFilterChain securityFilterChain(
      HttpSecurity http,
      @Qualifier("handlerExceptionResolver") HandlerExceptionResolver exceptionResolver)
      throws Exception {
    // 401/403 passam pelo ApiExceptionHandler para sair no mesmo formato Problem Details.
    AuthenticationEntryPoint entryPoint = (request, response, ex) -> {
      if (exceptionResolver.resolveException(request, response, null, ex) == null) {
        response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
      }
    };
    http.csrf(csrf -> csrf.disable())
        .cors(Customizer.withDefaults())
        .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
        .httpBasic(basic -> basic.disable())
        .formLogin(form -> form.disable())
        .oauth2ResourceServer(oauth -> oauth
            .bearerTokenResolver(ignoringPublicRoutes())
            .jwt(Customizer.withDefaults())
            .authenticationEntryPoint(entryPoint))
        .exceptionHandling(handling -> handling
            .authenticationEntryPoint(entryPoint)
            .accessDeniedHandler((request, response, ex) -> {
              if (exceptionResolver.resolveException(request, response, null, ex) == null) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
              }
            }))
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/health", "/health/**").permitAll()
            .requestMatchers(HttpMethod.POST, PUBLIC_AUTH_ROUTES).permitAll()
            .requestMatchers("/v3/api-docs", "/v3/api-docs.yaml", "/v3/api-docs/**", "/swagger-ui/**", "/swagger-ui.html").permitAll()
            .anyRequest().authenticated());
    return http.build();
  }

  /**
   * Rotas públicas ignoram o header Authorization: um access token vencido enviado junto com o
   * refresh não pode derrubar o próprio refresh com 401.
   */
  private static BearerTokenResolver ignoringPublicRoutes() {
    DefaultBearerTokenResolver delegate = new DefaultBearerTokenResolver();
    RequestMatcher publicRoutes = new OrRequestMatcher(
        Stream.concat(
                Arrays.stream(PUBLIC_AUTH_ROUTES)
                    .map(route -> PathPatternRequestMatcher.pathPattern(HttpMethod.POST, route)),
                Stream.of(PathPatternRequestMatcher.pathPattern("/health"), PathPatternRequestMatcher.pathPattern("/health/**")))
            .map(RequestMatcher.class::cast)
            .toList());
    return request -> publicRoutes.matches(request) ? null : delegate.resolve(request);
  }

  @Bean
  PasswordEncoder passwordEncoder() {
    return new BCryptPasswordEncoder();
  }

  @Bean
  CorsConfigurationSource corsConfigurationSource(CorsProperties properties) {
    CorsConfiguration config = new CorsConfiguration();
    config.setAllowedOrigins(properties.allowedOrigins());
    config.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
    config.setAllowedHeaders(List.of("Authorization", "Content-Type", "Accept"));
    // Autenticação por header Authorization (JWT), sem cookies.
    config.setAllowCredentials(false);
    config.setMaxAge(Duration.ofHours(1));

    UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
    source.registerCorsConfiguration("/**", config);
    return source;
  }
}

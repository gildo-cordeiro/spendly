package app.spendly.api.config;

import app.spendly.api.auth.AuthProperties;
import jakarta.servlet.http.HttpServletResponse;
import java.time.Duration;
import java.util.List;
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
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.servlet.HandlerExceptionResolver;

/** API stateless: tudo exige autenticação, exceto health, documentação e os endpoints públicos de auth. */
@Configuration
@EnableConfigurationProperties({CorsProperties.class, AuthProperties.class})
public class SecurityConfig {

  @Bean
  SecurityFilterChain securityFilterChain(
      HttpSecurity http,
      @Qualifier("handlerExceptionResolver") HandlerExceptionResolver exceptionResolver)
      throws Exception {
    // 401/403 passam pelo ApiExceptionHandler para sair no mesmo formato Problem Details.
    http.csrf(csrf -> csrf.disable())
        .cors(Customizer.withDefaults())
        .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
        .httpBasic(basic -> basic.disable())
        .formLogin(form -> form.disable())
        .exceptionHandling(handling -> handling
            .authenticationEntryPoint((request, response, ex) -> {
              if (exceptionResolver.resolveException(request, response, null, ex) == null) {
                response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
              }
            })
            .accessDeniedHandler((request, response, ex) -> {
              if (exceptionResolver.resolveException(request, response, null, ex) == null) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
              }
            }))
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/health", "/health/**").permitAll()
            .requestMatchers(HttpMethod.POST, "/v1/auth/register", "/v1/auth/email-verification/*").permitAll()
            .requestMatchers("/v3/api-docs", "/v3/api-docs.yaml", "/v3/api-docs/**", "/swagger-ui/**", "/swagger-ui.html").permitAll()
            .anyRequest().authenticated());
    return http.build();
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

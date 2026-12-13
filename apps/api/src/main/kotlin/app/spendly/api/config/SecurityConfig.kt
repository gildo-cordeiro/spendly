package app.spendly.api.config

import app.spendly.api.auth.AuthProperties
import jakarta.servlet.http.HttpServletResponse
import java.time.Duration
import org.springframework.beans.factory.annotation.Qualifier
import org.springframework.boot.context.properties.EnableConfigurationProperties
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.http.HttpMethod
import org.springframework.security.config.annotation.web.builders.HttpSecurity
import org.springframework.security.config.annotation.web.invoke
import org.springframework.security.config.http.SessionCreationPolicy
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder
import org.springframework.security.crypto.password.PasswordEncoder
import org.springframework.security.oauth2.server.resource.web.BearerTokenResolver
import org.springframework.security.oauth2.server.resource.web.DefaultBearerTokenResolver
import org.springframework.security.web.AuthenticationEntryPoint
import org.springframework.security.web.SecurityFilterChain
import org.springframework.security.web.access.AccessDeniedHandler
import org.springframework.security.web.servlet.util.matcher.PathPatternRequestMatcher.pathPattern
import org.springframework.security.web.util.matcher.OrRequestMatcher
import org.springframework.security.web.util.matcher.RequestMatcher
import org.springframework.web.cors.CorsConfiguration
import org.springframework.web.cors.CorsConfigurationSource
import org.springframework.web.cors.UrlBasedCorsConfigurationSource
import org.springframework.web.servlet.HandlerExceptionResolver

private val PUBLIC_AUTH_ROUTES = listOf(
    "/v1/auth/register",
    "/v1/auth/email-verification/*",
    "/v1/auth/login",
    "/v1/auth/refresh",
    "/v1/auth/logout",
)

private val DOCUMENTATION_ROUTES = listOf(
    "/v3/api-docs",
    "/v3/api-docs.yaml",
    "/v3/api-docs/**",
    "/swagger-ui/**",
    "/swagger-ui.html",
)

private val PUBLIC_REQUESTS: RequestMatcher = OrRequestMatcher(
    PUBLIC_AUTH_ROUTES.map { pathPattern(HttpMethod.POST, it) } +
        listOf(pathPattern("/health"), pathPattern("/health/**")),
)

/** API stateless: tudo exige autenticação, exceto health, documentação e os endpoints públicos de auth. */
@Configuration
@EnableConfigurationProperties(CorsProperties::class, AuthProperties::class)
class SecurityConfig {

    @Bean
    fun securityFilterChain(
        http: HttpSecurity,
        @Qualifier("handlerExceptionResolver") exceptionResolver: HandlerExceptionResolver,
    ): SecurityFilterChain {
        // 401/403 passam pelo ApiExceptionHandler para sair no mesmo formato Problem Details.
        val entryPoint = AuthenticationEntryPoint { request, response, ex ->
            if (exceptionResolver.resolveException(request, response, null, ex) == null) {
                response.sendError(HttpServletResponse.SC_UNAUTHORIZED)
            }
        }
        http {
            csrf { disable() }
            cors { }
            sessionManagement { sessionCreationPolicy = SessionCreationPolicy.STATELESS }
            httpBasic { disable() }
            formLogin { disable() }
            oauth2ResourceServer {
                bearerTokenResolver = ignoringPublicRequests()
                jwt { }
                authenticationEntryPoint = entryPoint
            }
            exceptionHandling {
                authenticationEntryPoint = entryPoint
                accessDeniedHandler = AccessDeniedHandler { request, response, ex ->
                    if (exceptionResolver.resolveException(request, response, null, ex) == null) {
                        response.sendError(HttpServletResponse.SC_FORBIDDEN)
                    }
                }
            }
            authorizeHttpRequests {
                authorize(PUBLIC_REQUESTS, permitAll)
                DOCUMENTATION_ROUTES.forEach { authorize(pathPattern(it), permitAll) }
                authorize(anyRequest, authenticated)
            }
        }
        return http.build()
    }

    /**
     * Rotas públicas ignoram o header Authorization: um access token vencido enviado junto com o
     * refresh não pode derrubar o próprio refresh com 401.
     */
    private fun ignoringPublicRequests(): BearerTokenResolver {
        val delegate = DefaultBearerTokenResolver()
        return BearerTokenResolver { request -> if (PUBLIC_REQUESTS.matches(request)) null else delegate.resolve(request) }
    }

    @Bean
    fun passwordEncoder(): PasswordEncoder = BCryptPasswordEncoder()

    @Bean
    fun corsConfigurationSource(properties: CorsProperties): CorsConfigurationSource {
        val config = CorsConfiguration().apply {
            allowedOrigins = properties.allowedOrigins
            allowedMethods = listOf("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS")
            allowedHeaders = listOf("Authorization", "Content-Type", "Accept")
            // Autenticação por header Authorization (JWT), sem cookies.
            allowCredentials = false
            setMaxAge(Duration.ofHours(1))
        }
        return UrlBasedCorsConfigurationSource().apply { registerCorsConfiguration("/**", config) }
    }
}

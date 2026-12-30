package app.spendly.api.config

import app.spendly.api.auth.token.AuthProperties
import app.spendly.api.auth.web.WebRefreshCookie
import app.spendly.api.job.JobProperties
import app.spendly.api.oauth.OAuthProperties
import jakarta.servlet.http.HttpServletResponse
import java.time.Duration
import org.springframework.beans.factory.annotation.Qualifier
import org.springframework.boot.context.properties.EnableConfigurationProperties
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpMethod
import org.springframework.security.config.annotation.web.builders.HttpSecurity
import org.springframework.security.config.annotation.web.invoke
import org.springframework.security.config.http.SessionCreationPolicy
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder
import org.springframework.security.crypto.password.PasswordEncoder
import org.springframework.security.oauth2.core.OAuth2AuthenticationException
import org.springframework.security.oauth2.server.resource.web.BearerTokenResolver
import org.springframework.security.oauth2.server.resource.web.authentication.BearerTokenAuthenticationFilter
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
    "/v1/auth/password-reset/*",
    "/v1/auth/login",
    "/v1/auth/refresh",
    "/v1/auth/logout",
    "/v1/auth/web/login",
    "/v1/auth/web/refresh",
    "/v1/auth/web/logout",
)

private val DOCUMENTATION_ROUTES = listOf(
    "/v3/api-docs",
    "/v3/api-docs.yaml",
    "/v3/api-docs/**",
    "/swagger-ui/**",
    "/swagger-ui.html",
)

private val OAUTH_ROUTES = listOf(
    pathPattern(HttpMethod.GET, "/.well-known/oauth-authorization-server"),
    pathPattern(HttpMethod.POST, "/oauth/register"),
    pathPattern(HttpMethod.GET, "/oauth/authorize"),
    pathPattern(HttpMethod.POST, "/oauth/authorize"),
    pathPattern(HttpMethod.POST, "/oauth/token"),
)

private val PUBLIC_REQUESTS: RequestMatcher = OrRequestMatcher(
    PUBLIC_AUTH_ROUTES.map { pathPattern(HttpMethod.POST, it) } +
        OAUTH_ROUTES +
        listOf(pathPattern("/health"), pathPattern("/health/**"), pathPattern(HttpMethod.POST, "/internal/jobs/**")),
)

@Configuration
@EnableConfigurationProperties(
    CorsProperties::class,
    AuthProperties::class,
    WebRefreshCookie::class,
    OAuthProperties::class,
    JobProperties::class,
)
class SecurityConfig {

    @Bean
    fun securityFilterChain(
        http: HttpSecurity,
        @Qualifier("handlerExceptionResolver") exceptionResolver: HandlerExceptionResolver,
        oauth: OAuthProperties,
    ): SecurityFilterChain {
        val entryPoint = AuthenticationEntryPoint { request, response, ex ->
            if (request.requestURI.trimEnd('/') == MCP_PATH) {
                response.setHeader(
                    HttpHeaders.WWW_AUTHENTICATE,
                    "Bearer resource_metadata=\"${oauth.url("/.well-known/oauth-protected-resource")}\"" +
                        if (ex is OAuth2AuthenticationException) ", error=\"invalid_token\"" else "",
                )
            }
            if (exceptionResolver.resolveException(request, response, null, ex) == null) {
                response.sendError(HttpServletResponse.SC_UNAUTHORIZED)
            }
        }
        val accessDenied = AccessDeniedHandler { request, response, ex ->
            if (exceptionResolver.resolveException(request, response, null, ex) == null) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN)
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
                accessDeniedHandler = accessDenied
            }
            addFilterAfter<BearerTokenAuthenticationFilter>(ConnectorScopeFilter(entryPoint, accessDenied))
            authorizeHttpRequests {
                authorize(PUBLIC_REQUESTS, permitAll)
                DOCUMENTATION_ROUTES.forEach { authorize(pathPattern(it), permitAll) }
                authorize(anyRequest, authenticated)
            }
        }
        http.oauth2ResourceServer { resourceServer ->
            resourceServer.protectedResourceMetadata { metadata ->
                metadata.protectedResourceMetadataCustomizer { builder ->
                    builder.resource(oauth.url(MCP_PATH))
                    builder.authorizationServers { servers -> servers.clear(); servers.add(oauth.url("")) }
                }
            }
        }
        return http.build()
    }

    private fun ignoringPublicRequests(): BearerTokenResolver {
        val delegate = DefaultBearerTokenResolver()
        return BearerTokenResolver { request -> if (PUBLIC_REQUESTS.matches(request)) null else delegate.resolve(request) }
    }

    @Bean
    fun passwordEncoder(): PasswordEncoder = BCryptPasswordEncoder()

    @Bean
    fun corsConfigurationSource(properties: CorsProperties, oauth: OAuthProperties): CorsConfigurationSource {
        val config = CorsConfiguration().apply {
            allowedOrigins = properties.allowedOrigins
            allowedMethods = listOf("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS")
            allowedHeaders = listOf("Authorization", "Content-Type", "Accept")
            allowCredentials = false
            setMaxAge(Duration.ofHours(1))
        }
        // O navegador envia Origin ao postar o formulário de login do conector; atrás do Cloud Run a API vê http e
        // trata a própria origem https como outra, então ela precisa constar só nesta rota.
        val loginForm = CorsConfiguration().apply {
            allowedOrigins = listOf(oauth.publicBaseUrl.let { "${it.scheme}://${it.authority}" })
            allowedMethods = listOf("GET", "POST")
            allowCredentials = false
        }
        return UrlBasedCorsConfigurationSource().apply {
            registerCorsConfiguration("/oauth/authorize", loginForm)
            registerCorsConfiguration("/**", config)
        }
    }
}

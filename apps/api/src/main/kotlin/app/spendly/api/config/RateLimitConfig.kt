package app.spendly.api.config

import app.spendly.api.auth.ratelimit.AuthRateLimitInterceptor
import app.spendly.api.auth.ratelimit.RateLimitProperties
import org.springframework.boot.context.properties.EnableConfigurationProperties
import org.springframework.context.annotation.Configuration
import org.springframework.web.servlet.config.annotation.InterceptorRegistry
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer

@Configuration
@EnableConfigurationProperties(RateLimitProperties::class)
internal class RateLimitConfig(private val interceptor: AuthRateLimitInterceptor) : WebMvcConfigurer {

    override fun addInterceptors(registry: InterceptorRegistry) {
        registry.addInterceptor(interceptor)
            .addPathPatterns("/v1/auth/**", "/oauth/register", "/oauth/authorize", "/oauth/token")
            .excludePathPatterns("/v1/auth/sessions/**")
    }
}

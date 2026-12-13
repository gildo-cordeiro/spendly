package app.spendly.api.config

import org.springframework.context.annotation.Configuration
import org.springframework.web.bind.annotation.RestController
import org.springframework.web.method.HandlerTypePredicate
import org.springframework.web.servlet.config.annotation.PathMatchConfigurer
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer

/** Prefixa com /v1 todos os controllers de negócio da API; health e docs ficam fora. */
@Configuration
class ApiVersionConfig : WebMvcConfigurer {

    override fun configurePathMatch(configurer: PathMatchConfigurer) {
        configurer.addPathPrefix(
            CURRENT_VERSION_PREFIX,
            HandlerTypePredicate.forBasePackage("app.spendly.api")
                .and(HandlerTypePredicate.forAnnotation(RestController::class.java)),
        )
    }

    companion object {
        const val CURRENT_VERSION_PREFIX = "/v1"
    }
}

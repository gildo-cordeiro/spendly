package app.spendly.api.sharedaccount.web

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.ProfileResolver
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.models.media.StringSchema
import io.swagger.v3.oas.models.parameters.QueryParameter
import org.springdoc.core.customizers.OperationCustomizer
import org.springdoc.core.utils.SpringDocUtils
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.core.MethodParameter
import org.springframework.security.core.context.SecurityContextHolder
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.support.WebDataBinderFactory
import org.springframework.web.context.request.NativeWebRequest
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException
import org.springframework.web.method.support.HandlerMethodArgumentResolver
import org.springframework.web.method.support.ModelAndViewContainer
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer

private const val PROFILE_PARAMETER = "profile"

@Target(AnnotationTarget.VALUE_PARAMETER)
@Retention(AnnotationRetention.RUNTIME)
annotation class ActiveOwnership

internal class OwnershipArgumentResolver(private val profiles: ProfileResolver) : HandlerMethodArgumentResolver {

    override fun supportsParameter(parameter: MethodParameter): Boolean =
        parameter.hasParameterAnnotation(ActiveOwnership::class.java) && parameter.parameterType == Ownership::class.java

    override fun resolveArgument(
        parameter: MethodParameter,
        mavContainer: ModelAndViewContainer?,
        webRequest: NativeWebRequest,
        binderFactory: WebDataBinderFactory?,
    ): Ownership {
        val jwt = SecurityContextHolder.getContext().authentication?.principal as? Jwt
            ?: throw ApiException(ErrorCode.UNAUTHORIZED)
        return profiles.resolve(jwt.userId, requestedProfile(webRequest, parameter))
    }

    private fun requestedProfile(webRequest: NativeWebRequest, parameter: MethodParameter): Profile {
        val raw = webRequest.getParameter(PROFILE_PARAMETER)?.takeIf { it.isNotEmpty() } ?: return Profile.PERSONAL
        return Profile.entries.firstOrNull { it.name == raw }
            ?: throw MethodArgumentTypeMismatchException(raw, Profile::class.java, PROFILE_PARAMETER, parameter, null)
    }
}

@Configuration
class ActiveOwnershipConfig(private val profiles: ProfileResolver) : WebMvcConfigurer {

    override fun addArgumentResolvers(resolvers: MutableList<HandlerMethodArgumentResolver>) {
        resolvers.add(OwnershipArgumentResolver(profiles))
    }

    @Bean
    fun profileParameterCustomizer(): OperationCustomizer = OperationCustomizer { operation, handlerMethod ->
        if (handlerMethod.methodParameters.any { it.hasParameterAnnotation(ActiveOwnership::class.java) }) {
            operation.addParametersItem(
                QueryParameter().name(PROFILE_PARAMETER).required(false).schema(
                    StringSchema()
                        ._default(Profile.PERSONAL.name)
                        .description("Perfil ativo: o pessoal do usuário ou o do casal (conta compartilhada)")
                        ._enum(Profile.entries.map { it.name }),
                ),
            )
        }
        operation
    }

    companion object {
        init {
            SpringDocUtils.getConfig().addRequestWrapperToIgnore(Ownership::class.java)
        }
    }
}

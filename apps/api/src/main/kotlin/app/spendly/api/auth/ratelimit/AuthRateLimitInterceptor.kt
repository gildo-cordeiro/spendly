package app.spendly.api.auth.ratelimit

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import jakarta.servlet.http.HttpServletRequest
import jakarta.servlet.http.HttpServletResponse
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpMethod
import org.springframework.stereotype.Component
import org.springframework.web.servlet.HandlerInterceptor

@Component
internal class AuthRateLimitInterceptor(
    private val properties: RateLimitProperties,
    private val clientIp: ClientIpResolver,
) : HandlerInterceptor {

    private val limiter = FixedWindowRateLimiter()

    override fun preHandle(request: HttpServletRequest, response: HttpServletResponse, handler: Any): Boolean {
        val bucket = bucketOf(request) ?: return true
        val (limit, window) = when (bucket) {
            Bucket.LOGIN -> properties.loginLimit to properties.loginWindow
            Bucket.REGISTER -> properties.registerLimit to properties.registerWindow
            Bucket.EMAIL -> properties.emailLimit to properties.emailWindow
            Bucket.OAUTH_REGISTER -> properties.oauthRegisterLimit to properties.oauthRegisterWindow
            Bucket.OAUTH_TOKEN -> properties.oauthTokenLimit to properties.oauthTokenWindow
        }
        val retryAfter = limiter.hit("${bucket.name}:${clientIp.resolve(request)}", limit, window) ?: return true
        response.setHeader(HttpHeaders.RETRY_AFTER, retryAfter.seconds.coerceAtLeast(1).toString())
        throw ApiException(ErrorCode.TOO_MANY_REQUESTS)
    }

    private enum class Bucket { LOGIN, REGISTER, EMAIL, OAUTH_REGISTER, OAUTH_TOKEN }

    private fun bucketOf(request: HttpServletRequest): Bucket? = when (request.requestURI.trimEnd('/')) {
        "/v1/auth/login", "/v1/auth/web/login" -> Bucket.LOGIN
        "/oauth/authorize" -> Bucket.LOGIN.takeIf { request.method == HttpMethod.POST.name() }
        "/oauth/register" -> Bucket.OAUTH_REGISTER
        "/oauth/token" -> Bucket.OAUTH_TOKEN
        "/v1/auth/register" -> Bucket.REGISTER
        "/v1/auth/email-verification/resend", "/v1/auth/password-reset/request" -> Bucket.EMAIL
        else -> null
    }
}

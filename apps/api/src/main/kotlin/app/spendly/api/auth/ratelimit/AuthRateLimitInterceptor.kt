package app.spendly.api.auth.ratelimit

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import jakarta.servlet.http.HttpServletRequest
import jakarta.servlet.http.HttpServletResponse
import org.springframework.http.HttpHeaders
import org.springframework.stereotype.Component
import org.springframework.web.servlet.HandlerInterceptor

@Component
internal class AuthRateLimitInterceptor(
    private val properties: RateLimitProperties,
    private val clientIp: ClientIpResolver,
) : HandlerInterceptor {

    private val limiter = FixedWindowRateLimiter()

    override fun preHandle(request: HttpServletRequest, response: HttpServletResponse, handler: Any): Boolean {
        val bucket = bucketOf(request.requestURI) ?: return true
        val (limit, window) = when (bucket) {
            Bucket.LOGIN -> properties.loginLimit to properties.loginWindow
            Bucket.REGISTER -> properties.registerLimit to properties.registerWindow
            Bucket.EMAIL -> properties.emailLimit to properties.emailWindow
        }
        val retryAfter = limiter.hit("${bucket.name}:${clientIp.resolve(request)}", limit, window) ?: return true
        response.setHeader(HttpHeaders.RETRY_AFTER, retryAfter.seconds.coerceAtLeast(1).toString())
        throw ApiException(ErrorCode.TOO_MANY_REQUESTS)
    }

    private enum class Bucket { LOGIN, REGISTER, EMAIL }

    private fun bucketOf(path: String): Bucket? = when (path.trimEnd('/')) {
        "/v1/auth/login", "/v1/auth/web/login" -> Bucket.LOGIN
        "/v1/auth/register" -> Bucket.REGISTER
        "/v1/auth/email-verification/resend", "/v1/auth/password-reset/request" -> Bucket.EMAIL
        else -> null
    }
}

package app.spendly.api.auth.web

import java.time.Duration
import java.time.Instant
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue
import org.springframework.http.ResponseCookie

const val WEB_REFRESH_COOKIE = "spendly_refresh"
const val WEB_AUTH_PATH = "/v1/auth/web"

@ConfigurationProperties(prefix = "spendly.auth.web-cookie")
class WebRefreshCookie(@DefaultValue("true") val secure: Boolean) {

    fun issue(token: String, expiresAt: Instant): ResponseCookie =
        builder(token).maxAge(Duration.between(Instant.now(), expiresAt).coerceAtLeast(Duration.ZERO)).build()

    fun clear(): ResponseCookie = builder("").maxAge(Duration.ZERO).build()

    private fun builder(value: String): ResponseCookie.ResponseCookieBuilder =
        ResponseCookie.from(WEB_REFRESH_COOKIE, value)
            .httpOnly(true)
            .secure(secure)
            .sameSite("Strict")
            .path(WEB_AUTH_PATH)
}

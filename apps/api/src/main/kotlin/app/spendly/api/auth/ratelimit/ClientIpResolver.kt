package app.spendly.api.auth.ratelimit

import jakarta.servlet.http.HttpServletRequest
import java.security.MessageDigest
import org.springframework.stereotype.Component

internal const val PROXY_SECRET_HEADER = "X-Spendly-Proxy-Secret"
internal const val PROXY_CLIENT_IP_HEADER = "X-Spendly-Client-IP"
private const val FORWARDED_FOR = "X-Forwarded-For"
private const val MAX_IP_LENGTH = 64

/**
 * O Cloud Run acrescenta o IP de quem conectou ao fim de `X-Forwarded-For`; o que vem antes é escrito pelo cliente
 * e pode ser forjado, então só a última entrada vale. Na web esse IP é o do Cloudflare, igual para todos os
 * navegadores: por isso o proxy manda o IP real num cabeçalho próprio, aceito só junto do segredo compartilhado.
 */
@Component
internal class ClientIpResolver(properties: RateLimitProperties) {

    private val proxySecret: ByteArray? = properties.proxySecret?.trim()?.takeIf { it.isNotEmpty() }?.toByteArray()

    fun resolve(request: HttpServletRequest): String =
        proxiedClientIp(request) ?: lastForwardedFor(request) ?: request.remoteAddr.orEmpty()

    private fun proxiedClientIp(request: HttpServletRequest): String? {
        val secret = proxySecret ?: return null
        val provided = request.getHeader(PROXY_SECRET_HEADER) ?: return null
        if (!MessageDigest.isEqual(provided.trim().toByteArray(), secret)) return null
        return request.getHeader(PROXY_CLIENT_IP_HEADER)?.trim()?.takeIf { it.isNotEmpty() }?.take(MAX_IP_LENGTH)
    }

    private fun lastForwardedFor(request: HttpServletRequest): String? =
        request.getHeader(FORWARDED_FOR)?.substringAfterLast(',')?.trim()?.takeIf { it.isNotEmpty() }?.take(MAX_IP_LENGTH)
}

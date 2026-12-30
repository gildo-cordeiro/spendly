package app.spendly.api.oauth

import app.spendly.api.auth.service.AuthResult
import app.spendly.api.auth.service.AuthenticationService
import app.spendly.api.auth.token.OpaqueTokens
import app.spendly.api.error.ApiException
import java.net.URI
import java.security.MessageDigest
import java.time.Duration
import java.time.Instant
import java.util.Base64
import java.util.UUID
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import org.springframework.web.util.UriComponentsBuilder

private val CODE_TTL: Duration = Duration.ofSeconds(60)
private const val MAX_REDIRECT_URIS = 5
private const val MAX_URI_LENGTH = 500
private const val MAX_NAME_LENGTH = 100
private const val MAX_STATE_LENGTH = 500
private val LOOPBACK_HOSTS = setOf("localhost", "127.0.0.1", "[::1]")
private val CHALLENGE_FORMAT = Regex("^[A-Za-z0-9_-]{43}$")

class OAuthException(val error: String, val description: String, val status: Int = 400) : RuntimeException(description)

data class AuthorizationRequest(
    val clientId: UUID,
    val clientName: String,
    val redirectUri: String,
    val codeChallenge: String,
    val state: String?,
)

fun AuthorizationRequest.redirectUrl(vararg extra: Pair<String, String>): String {
    val builder = UriComponentsBuilder.fromUriString(redirectUri)
    extra.forEach { (name, value) -> builder.queryParam(name, value) }
    state?.let { builder.queryParam("state", it) }
    return builder.encode().build().toUriString()
}

data class OAuthTokens(
    val accessToken: String,
    val expiresInSeconds: Long,
    val refreshToken: String,
) {
    override fun toString() = "OAuthTokens[expiresInSeconds=$expiresInSeconds]"
}

@Service
internal class OAuthService(
    private val clients: OAuthClientRepository,
    private val codes: OAuthAuthorizationCodeRepository,
    private val authentication: AuthenticationService,
    private val properties: OAuthProperties,
) {

    @Transactional
    fun register(name: String?, redirectUris: List<String>?): OAuthClient {
        val cleanName = name?.trim()?.takeIf { it.isNotEmpty() }?.take(MAX_NAME_LENGTH) ?: "Aplicativo"
        val uris = redirectUris.orEmpty().map { it.trim() }
        if (uris.isEmpty() || uris.size > MAX_REDIRECT_URIS || !uris.all(::isAcceptableRedirect)) {
            throw OAuthException("invalid_redirect_uri", "redirect_uris deve ter de 1 a $MAX_REDIRECT_URIS URLs https de hosts permitidos (ou localhost).")
        }
        return clients.save(OAuthClient(cleanName, uris.distinct(), Instant.now()))
    }

    @Transactional(readOnly = true)
    fun validate(
        clientId: String?,
        redirectUri: String?,
        responseType: String?,
        codeChallenge: String?,
        codeChallengeMethod: String?,
        state: String?,
    ): AuthorizationRequest {
        val client = clientId?.let(::parseId)?.let(clients::findByIdOrNull)
            ?: throw OAuthException("invalid_client", "Aplicativo não registrado.")
        if (redirectUri == null || redirectUri !in client.redirectUris) {
            throw OAuthException("invalid_request", "redirect_uri não registrado para este aplicativo.")
        }
        if (state != null && state.length > MAX_STATE_LENGTH) {
            throw OAuthException("invalid_request", "state excede $MAX_STATE_LENGTH caracteres.")
        }
        if (responseType != "code") throw OAuthException("unsupported_response_type", "Só response_type=code é aceito.")
        if (codeChallengeMethod != "S256" || codeChallenge == null || !CHALLENGE_FORMAT.matches(codeChallenge)) {
            throw OAuthException("invalid_request", "PKCE com code_challenge_method=S256 é obrigatório.")
        }
        return AuthorizationRequest(client.id, client.name, redirectUri, codeChallenge, state)
    }

    @Transactional
    fun approve(request: AuthorizationRequest, email: String, password: String): String =
        issueCode(request, authentication.verifyCredentials(email, password).id)

    @Transactional
    fun approve(request: AuthorizationRequest, userId: UUID): String = issueCode(request, userId)

    private fun issueCode(request: AuthorizationRequest, userId: UUID): String {
        val now = Instant.now()
        val code = OpaqueTokens.generate()
        codes.save(
            OAuthAuthorizationCode(
                OpaqueTokens.hash(code),
                request.clientId,
                userId,
                request.redirectUri,
                request.codeChallenge,
                now.plus(CODE_TTL),
                now,
            ),
        )
        return code
    }

    @Transactional(noRollbackFor = [OAuthException::class])
    fun exchange(clientId: String?, code: String?, redirectUri: String?, codeVerifier: String?): OAuthTokens {
        val client = clientId?.let(::parseId)?.let(clients::findByIdOrNull)
            ?: throw OAuthException("invalid_client", "Aplicativo não registrado.", 401)
        val stored = code?.let { codes.findByCodeHashForUpdate(OpaqueTokens.hash(it)) }
        val now = Instant.now()
        val valid = stored != null && stored.clientId == client.id && stored.usedAt == null &&
            stored.expiresAt.isAfter(now) && stored.redirectUri == redirectUri &&
            codeVerifier != null && pkceMatches(codeVerifier, stored.codeChallenge)
        if (stored == null || !valid) {
            stored?.takeIf { it.usedAt == null }?.consume(now)
            throw OAuthException("invalid_grant", "Código inválido, expirado ou já usado.")
        }
        stored.consume(now)
        val user = authentication.userOf(stored.userId) ?: throw OAuthException("invalid_grant", "Usuário não existe mais.")
        return authentication.startSession(user, "Claude (${client.name})".take(MAX_NAME_LENGTH), client.id).toTokens(now)
    }

    @Transactional
    fun refresh(clientId: String?, refreshToken: String?): OAuthTokens {
        val client = clientId?.let(::parseId)?.let(clients::findByIdOrNull)
            ?: throw OAuthException("invalid_client", "Aplicativo não registrado.", 401)
        val result = try {
            authentication.refresh(refreshToken.orEmpty(), client.id)
        } catch (_: ApiException) {
            throw OAuthException("invalid_grant", "Refresh token inválido, expirado ou revogado.")
        }
        return result.toTokens(Instant.now())
    }

    private fun AuthResult.toTokens(now: Instant) = OAuthTokens(
        accessToken,
        Duration.between(now, accessTokenExpiresAt).seconds.coerceAtLeast(0),
        refreshToken,
    )

    private fun pkceMatches(verifier: String, challenge: String): Boolean {
        val digest = MessageDigest.getInstance("SHA-256").digest(verifier.toByteArray(Charsets.US_ASCII))
        val computed = Base64.getUrlEncoder().withoutPadding().encodeToString(digest)
        return MessageDigest.isEqual(computed.toByteArray(), challenge.toByteArray())
    }

    private fun parseId(raw: String): UUID? = runCatching { UUID.fromString(raw) }.getOrNull()

    private fun isAcceptableRedirect(raw: String): Boolean {
        if (raw.length > MAX_URI_LENGTH) return false
        val uri = runCatching { URI(raw) }.getOrNull() ?: return false
        if (!uri.isAbsolute || uri.fragment != null || uri.userInfo != null || uri.host == null) return false
        return (uri.scheme == "https" && uri.host.lowercase() in properties.allowedRedirectHosts) ||
            (uri.scheme == "http" && uri.host in LOOPBACK_HOSTS)
    }
}

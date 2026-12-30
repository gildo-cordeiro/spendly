package app.spendly.api.auth.service

import app.spendly.api.auth.domain.AuthSession
import app.spendly.api.auth.domain.RefreshToken
import app.spendly.api.auth.repository.AuthSessionRepository
import app.spendly.api.auth.repository.RefreshTokenRepository
import app.spendly.api.auth.token.AccessTokenIssuer
import app.spendly.api.auth.token.OpaqueTokens
import app.spendly.api.auth.token.TokenProperties
import app.spendly.api.auth.web.fitsBcrypt
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.user.domain.User
import app.spendly.api.user.normalizeEmail
import app.spendly.api.user.repository.UserRepository
import java.time.Instant
import java.util.UUID
import org.springframework.data.repository.findByIdOrNull
import org.springframework.security.crypto.password.PasswordEncoder
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

data class AuthResult(
    val user: User,
    val accessToken: String,
    val accessTokenExpiresAt: Instant,
    val refreshToken: String,
    val refreshTokenExpiresAt: Instant,
) {
    override fun toString() = "AuthResult[user=${user.id}]"
}

data class SessionView(
    val id: UUID,
    val deviceName: String?,
    val createdAt: Instant,
    val lastUsedAt: Instant,
    val current: Boolean,
)

@Service
class AuthenticationService internal constructor(
    private val users: UserRepository,
    private val sessions: AuthSessionRepository,
    private val refreshTokens: RefreshTokenRepository,
    private val passwordEncoder: PasswordEncoder,
    private val accessTokens: AccessTokenIssuer,
    private val properties: TokenProperties,
    private val throttle: LoginThrottle,
) {
    private val dummyPasswordHash: String = checkNotNull(passwordEncoder.encode(OpaqueTokens.generate()))

    @Transactional
    fun login(email: String, password: String, deviceName: String?): AuthResult =
        startSession(verifyCredentials(email, password), deviceName)

    fun verifyCredentials(email: String, password: String): User {
        val normalized = normalizeEmail(email)
        throttle.ensureAllowed(normalized)
        val user = findVerified(normalized, password)
        if (user == null) {
            throttle.recordFailure(normalized)
            throw ApiException(ErrorCode.INVALID_CREDENTIALS)
        }
        throttle.clear(normalized)
        return user
    }

    private fun findVerified(normalizedEmail: String, password: String): User? {
        val user = users.findByEmail(normalizedEmail)
        val passwordMatches =
            password.fitsBcrypt() && passwordEncoder.matches(password, user?.passwordHash ?: dummyPasswordHash)
        return user?.takeIf { passwordMatches }
    }

    @Transactional(readOnly = true)
    fun isConnectorSession(sessionId: UUID): Boolean = sessions.findByIdOrNull(sessionId)?.oauthClientId != null

    @Transactional(readOnly = true)
    fun userOf(id: UUID): User? = users.findByIdOrNull(id)

    @Transactional
    fun startSession(user: User, deviceName: String?, oauthClientId: UUID? = null): AuthResult {
        val now = Instant.now()
        val session = sessions.save(
            AuthSession(user.id, deviceName?.takeIf { it.isNotBlank() }?.trim(), now, oauthClientId),
        )
        return issueTokens(user, session, now)
    }

    @Transactional(noRollbackFor = [ApiException::class])
    fun refresh(rawToken: String, oauthClientId: UUID? = null): AuthResult {
        val tokenHash = OpaqueTokens.hash(rawToken)
        val sessionId = refreshTokens.findSessionIdByTokenHash(tokenHash) ?: throw invalidRefresh()
        val session = sessions.findByIdForUpdate(sessionId) ?: throw invalidRefresh()
        val token = refreshTokens.findByTokenHash(tokenHash) ?: throw invalidRefresh()
        val now = Instant.now()
        if (session.oauthClientId != oauthClientId) throw invalidRefresh()
        if (session.isRevoked || token.isExpired(now)) {
            throw invalidRefresh()
        }
        if (token.isUsed) {
            session.revoke(now)
            throw invalidRefresh()
        }
        token.markUsed(now)
        session.touch(now)
        val user = users.findByIdOrNull(session.userId) ?: throw invalidRefresh()
        return issueTokens(user, session, now)
    }

    @Transactional
    fun logout(rawToken: String) {
        refreshTokens.findSessionIdByTokenHash(OpaqueTokens.hash(rawToken))
            ?.let(sessions::findByIdForUpdate)
            ?.revoke(Instant.now())
    }

    @Transactional(readOnly = true)
    fun activeSessions(userId: UUID, currentSessionId: UUID?): List<SessionView> {
        val activeSince = Instant.now().minus(properties.refreshTokenTtl)
        return sessions.findActiveByUserId(userId, activeSince).map {
            SessionView(it.id, it.deviceName, it.createdAt, it.lastUsedAt, it.id == currentSessionId)
        }
    }

    @Transactional
    fun revokeSession(userId: UUID, sessionId: UUID) {
        val session = sessions.findByIdAndUserId(sessionId, userId)?.takeUnless { it.isRevoked }
            ?: throw ApiException(ErrorCode.NOT_FOUND)
        session.revoke(Instant.now())
    }

    private fun issueTokens(user: User, session: AuthSession, now: Instant): AuthResult {
        val refresh = OpaqueTokens.generate()
        val refreshExpiresAt = now.plus(properties.refreshTokenTtl)
        refreshTokens.save(RefreshToken(session.id, OpaqueTokens.hash(refresh), now, refreshExpiresAt))
        val access = accessTokens.issue(user.id, session.id, now, connector = session.oauthClientId != null)
        return AuthResult(user, access.value, access.expiresAt, refresh, refreshExpiresAt)
    }

    private fun invalidRefresh() = ApiException(ErrorCode.INVALID_REFRESH_TOKEN)
}

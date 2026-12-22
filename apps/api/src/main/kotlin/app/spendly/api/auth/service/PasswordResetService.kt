package app.spendly.api.auth.service

import app.spendly.api.auth.domain.PasswordResetToken
import app.spendly.api.auth.event.PasswordResetEmailRequested
import app.spendly.api.auth.repository.AuthSessionRepository
import app.spendly.api.auth.repository.PasswordResetTokenRepository
import app.spendly.api.auth.token.AuthProperties
import app.spendly.api.auth.token.OpaqueTokens
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.user.domain.User
import app.spendly.api.user.normalizeEmail
import app.spendly.api.user.repository.UserRepository
import java.time.Instant
import org.springframework.context.ApplicationEventPublisher
import org.springframework.data.repository.findByIdOrNull
import org.springframework.security.crypto.password.PasswordEncoder
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class PasswordResetService internal constructor(
    private val tokens: PasswordResetTokenRepository,
    private val users: UserRepository,
    private val sessions: AuthSessionRepository,
    private val passwordEncoder: PasswordEncoder,
    private val properties: AuthProperties,
    private val events: ApplicationEventPublisher,
) {

    @Transactional
    fun request(email: String) {
        val now = Instant.now()
        users.findByEmail(normalizeEmail(email))
            ?.takeIf { outsideCooldown(it, now) }
            ?.let { issue(it, now) }
    }

    @Transactional
    fun confirm(token: String, newPassword: String) {
        val now = Instant.now()
        val tokenHash = OpaqueTokens.hash(token)
        if (tokens.consume(tokenHash, now) == 0) {
            throw ApiException(ErrorCode.INVALID_PASSWORD_RESET_TOKEN)
        }
        val consumed = checkNotNull(tokens.findByTokenHash(tokenHash))
        val user = checkNotNull(users.findByIdOrNull(consumed.userId))
        user.changePasswordHash(checkNotNull(passwordEncoder.encode(newPassword)), now)
        sessions.revokeAllByUserId(user.id, now)
        tokens.deleteUnusedByUserId(user.id)
    }

    private fun issue(user: User, now: Instant) {
        tokens.deleteUnusedByUserId(user.id)
        val token = OpaqueTokens.generate()
        tokens.save(PasswordResetToken(user.id, OpaqueTokens.hash(token), now, now.plus(properties.passwordResetTtl)))
        events.publishEvent(PasswordResetEmailRequested(user.email, user.name, token))
    }

    private fun outsideCooldown(user: User, now: Instant): Boolean {
        val last = tokens.findFirstByUserIdOrderByCreatedAtDesc(user.id) ?: return true
        return !last.createdAt.plus(properties.passwordResetCooldown).isAfter(now)
    }
}

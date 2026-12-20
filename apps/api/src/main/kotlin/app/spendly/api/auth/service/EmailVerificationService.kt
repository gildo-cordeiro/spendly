package app.spendly.api.auth.service

import app.spendly.api.auth.domain.EmailVerificationToken
import app.spendly.api.auth.event.VerificationEmailRequested
import app.spendly.api.auth.repository.EmailVerificationTokenRepository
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
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class EmailVerificationService internal constructor(
    private val tokens: EmailVerificationTokenRepository,
    private val users: UserRepository,
    private val properties: AuthProperties,
    private val events: ApplicationEventPublisher,
) {

    @Transactional
    fun issue(user: User, now: Instant) {
        tokens.deleteUnusedByUserId(user.id)
        val token = OpaqueTokens.generate()
        tokens.save(
            EmailVerificationToken(user.id, OpaqueTokens.hash(token), now, now.plus(properties.emailVerificationTtl)),
        )
        events.publishEvent(VerificationEmailRequested(user.email, user.name, token))
    }

    @Transactional
    fun confirm(token: String) {
        val now = Instant.now()
        val tokenHash = OpaqueTokens.hash(token)
        if (tokens.consume(tokenHash, now) == 0) {
            throw ApiException(ErrorCode.INVALID_VERIFICATION_TOKEN)
        }
        val consumed = checkNotNull(tokens.findByTokenHash(tokenHash))
        checkNotNull(users.findByIdOrNull(consumed.userId)).markEmailVerified(now)
    }

    @Transactional
    fun resend(email: String) {
        val now = Instant.now()
        users.findByEmail(normalizeEmail(email))
            ?.takeIf { !it.isEmailVerified && outsideCooldown(it, now) }
            ?.let { issue(it, now) }
    }

    private fun outsideCooldown(user: User, now: Instant): Boolean {
        val last = tokens.findFirstByUserIdOrderByCreatedAtDesc(user.id) ?: return true
        return !last.createdAt.plus(properties.emailVerificationResendCooldown).isAfter(now)
    }
}

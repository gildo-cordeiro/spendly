package app.spendly.api.auth

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.user.User
import app.spendly.api.user.UserRepository
import app.spendly.api.user.normalizeEmail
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

    /** Não revela se o e-mail tem conta: quem chama responde igual em todos os casos. */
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

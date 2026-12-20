package app.spendly.api.auth.service

import app.spendly.api.category.service.CategoryService
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.user.domain.User
import app.spendly.api.user.normalizeEmail
import app.spendly.api.user.repository.UserRepository
import java.time.Instant
import org.springframework.dao.DataIntegrityViolationException
import org.springframework.security.crypto.password.PasswordEncoder
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val EMAIL_UNIQUE_INDEX = "users_email_key"

@Service
class RegistrationService(
    private val users: UserRepository,
    private val passwordEncoder: PasswordEncoder,
    private val emailVerification: EmailVerificationService,
    private val categories: CategoryService,
) {

    @Transactional
    fun register(name: String, email: String, password: String): User {
        val normalizedEmail = normalizeEmail(email)
        if (users.existsByEmail(normalizedEmail)) {
            throw ApiException(ErrorCode.EMAIL_ALREADY_REGISTERED)
        }
        val now = Instant.now()
        val user = try {
            users.saveAndFlush(User(name.trim(), normalizedEmail, checkNotNull(passwordEncoder.encode(password)), now))
        } catch (e: DataIntegrityViolationException) {
            if (e.violates(EMAIL_UNIQUE_INDEX)) throw ApiException(ErrorCode.EMAIL_ALREADY_REGISTERED)
            throw e
        }
        categories.createDefaults(Ownership.personal(user.id), now)
        emailVerification.issue(user, now)
        return user
    }

    private fun DataIntegrityViolationException.violates(constraint: String): Boolean =
        mostSpecificCause.message.orEmpty().contains(constraint)
}

package app.spendly.api.auth.service

import app.spendly.api.auth.repository.AuthSessionRepository
import app.spendly.api.auth.web.fitsBcrypt
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.user.repository.UserRepository
import java.time.Instant
import java.util.UUID
import org.springframework.data.repository.findByIdOrNull
import org.springframework.security.crypto.password.PasswordEncoder
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class PasswordChangeService internal constructor(
    private val users: UserRepository,
    private val sessions: AuthSessionRepository,
    private val passwordEncoder: PasswordEncoder,
    private val throttle: LoginThrottle,
) {

    @Transactional(noRollbackFor = [ApiException::class])
    fun change(userId: UUID, currentSessionId: UUID?, currentPassword: String, newPassword: String) {
        val user = users.findByIdOrNull(userId) ?: throw ApiException(ErrorCode.UNAUTHORIZED)
        val throttleKey = "troca-de-senha:${user.email}"
        throttle.ensureAllowed(throttleKey)
        if (!currentPassword.fitsBcrypt() || !passwordEncoder.matches(currentPassword, user.passwordHash)) {
            throttle.recordFailure(throttleKey)
            throw ApiException(ErrorCode.INVALID_CURRENT_PASSWORD)
        }
        throttle.clear(throttleKey)
        val now = Instant.now()
        user.changePasswordHash(checkNotNull(passwordEncoder.encode(newPassword)), now)
        if (currentSessionId == null) sessions.revokeAllByUserId(user.id, now)
        else sessions.revokeOthersByUserId(user.id, currentSessionId, now)
    }
}

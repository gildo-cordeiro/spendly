package app.spendly.api.user.service

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.user.domain.Mascot
import app.spendly.api.user.domain.User
import app.spendly.api.user.repository.UserRepository
import java.time.Instant
import java.util.UUID
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class UserAccountService(private val users: UserRepository) {

    @Transactional(readOnly = true)
    fun find(userId: UUID): User = users.findByIdOrNull(userId) ?: throw ApiException(ErrorCode.UNAUTHORIZED)

    @Transactional
    fun rename(userId: UUID, name: String): User =
        find(userId).also { it.rename(name.trim(), Instant.now()) }

    @Transactional
    fun changeMascot(userId: UUID, mascot: Mascot): User =
        find(userId).also { it.changeMascot(mascot, Instant.now()) }
}

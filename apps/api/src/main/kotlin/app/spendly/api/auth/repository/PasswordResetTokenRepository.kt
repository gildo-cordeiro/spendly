package app.spendly.api.auth.repository

import app.spendly.api.auth.domain.PasswordResetToken
import java.time.Instant
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

internal interface PasswordResetTokenRepository : JpaRepository<PasswordResetToken, UUID> {

    fun findByTokenHash(tokenHash: String): PasswordResetToken?

    fun findFirstByUserIdOrderByCreatedAtDesc(userId: UUID): PasswordResetToken?

    @Modifying
    @Query(
        """
        update PasswordResetToken t set t.usedAt = :now
        where t.tokenHash = :tokenHash and t.usedAt is null and t.expiresAt > :now
        """,
    )
    fun consume(tokenHash: String, now: Instant): Int

    @Modifying
    @Query("delete from PasswordResetToken t where t.userId = :userId and t.usedAt is null")
    fun deleteUnusedByUserId(userId: UUID)
}

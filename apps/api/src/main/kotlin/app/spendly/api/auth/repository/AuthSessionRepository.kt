package app.spendly.api.auth.repository

import app.spendly.api.auth.domain.AuthSession
import jakarta.persistence.LockModeType
import java.time.Instant
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Lock
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

internal interface AuthSessionRepository : JpaRepository<AuthSession, UUID> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from AuthSession s where s.id = :id")
    fun findByIdForUpdate(id: UUID): AuthSession?

    @Query(
        """
        select s from AuthSession s
        where s.userId = :userId and s.revokedAt is null and s.lastUsedAt > :activeSince
        order by s.lastUsedAt desc
        """,
    )
    fun findActiveByUserId(userId: UUID, activeSince: Instant): List<AuthSession>

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("update AuthSession s set s.revokedAt = :now where s.userId = :userId and s.revokedAt is null")
    fun revokeAllByUserId(userId: UUID, now: Instant): Int

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query(
        "update AuthSession s set s.revokedAt = :now " +
            "where s.userId = :userId and s.id <> :keepSessionId and s.revokedAt is null",
    )
    fun revokeOthersByUserId(userId: UUID, keepSessionId: UUID, now: Instant): Int

    fun findByIdAndUserId(id: UUID, userId: UUID): AuthSession?
}

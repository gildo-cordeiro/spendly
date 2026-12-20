package app.spendly.api.sharedaccount.repository

import app.spendly.api.sharedaccount.domain.InvitationStatus
import app.spendly.api.sharedaccount.domain.SharedAccountInvitation
import java.time.Instant
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

interface SharedAccountInvitationRepository : JpaRepository<SharedAccountInvitation, UUID> {

    fun findByTokenHash(tokenHash: String): SharedAccountInvitation?

    fun findByIdAndSharedAccountId(id: UUID, sharedAccountId: UUID): SharedAccountInvitation?

    fun findFirstBySharedAccountIdOrderByCreatedAtDesc(sharedAccountId: UUID): SharedAccountInvitation?

    @Query(
        """
        select i from SharedAccountInvitation i
        where i.sharedAccountId = :sharedAccountId and i.status = 'PENDING' and i.expiresAt > :now
        """,
    )
    fun findPending(sharedAccountId: UUID, now: Instant): List<SharedAccountInvitation>

    @Modifying
    @Query(
        """
        update SharedAccountInvitation i set i.status = :status, i.respondedAt = :now
        where i.id = :id and i.status = 'PENDING' and i.expiresAt > :now
        """,
    )
    fun respond(id: UUID, status: InvitationStatus, now: Instant): Int

    @Modifying
    @Query(
        """
        update SharedAccountInvitation i set i.status = 'CANCELED', i.respondedAt = :now
        where i.sharedAccountId = :sharedAccountId and i.status = 'PENDING'
        """,
    )
    fun cancelPending(sharedAccountId: UUID, now: Instant): Int

    @Modifying
    @Query(
        """
        update SharedAccountInvitation i set i.status = 'CANCELED', i.respondedAt = :now
        where i.sharedAccountId = :sharedAccountId and i.invitedBy = :invitedBy and i.status = 'PENDING'
        """,
    )
    fun cancelPendingBy(sharedAccountId: UUID, invitedBy: UUID, now: Instant): Int
}

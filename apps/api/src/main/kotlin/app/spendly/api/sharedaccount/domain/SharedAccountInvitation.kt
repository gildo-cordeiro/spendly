package app.spendly.api.sharedaccount.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "shared_account_invitations")
class SharedAccountInvitation(
    sharedAccountId: UUID,
    invitedBy: UUID,
    email: String,
    tokenHash: String,
    now: Instant,
    expiresAt: Instant,
) {
    @Column(name = "shared_account_id", nullable = false, updatable = false)
    var sharedAccountId: UUID = sharedAccountId
        protected set

    @Column(name = "invited_by", nullable = false, updatable = false)
    var invitedBy: UUID = invitedBy
        protected set

    @Column(nullable = false, updatable = false)
    var email: String = email
        protected set

    @Column(name = "token_hash", nullable = false, updatable = false)
    var tokenHash: String = tokenHash
        protected set

    @Column(name = "expires_at", nullable = false, updatable = false)
    var expiresAt: Instant = expiresAt
        protected set

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    var status: InvitationStatus = InvitationStatus.PENDING
        protected set

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "created_at", nullable = false, updatable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "responded_at")
    var respondedAt: Instant? = null
        protected set
}

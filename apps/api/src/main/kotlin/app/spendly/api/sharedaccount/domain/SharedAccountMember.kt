package app.spendly.api.sharedaccount.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "shared_account_members")
class SharedAccountMember(
    sharedAccountId: UUID,
    userId: UUID,
    now: Instant,
) {
    @Column(name = "shared_account_id", nullable = false, updatable = false)
    var sharedAccountId: UUID = sharedAccountId
        protected set

    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "joined_at", nullable = false)
    var joinedAt: Instant = now
        protected set
}

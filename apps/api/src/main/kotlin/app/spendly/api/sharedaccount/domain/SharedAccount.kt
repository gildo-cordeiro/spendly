package app.spendly.api.sharedaccount.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "shared_accounts")
class SharedAccount(
    name: String,
    createdBy: UUID,
    now: Instant,
) {
    @Column(nullable = false)
    var name: String = name
        protected set

    @Column(name = "created_by", nullable = false, updatable = false)
    var createdBy: UUID = createdBy
        protected set

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set
}

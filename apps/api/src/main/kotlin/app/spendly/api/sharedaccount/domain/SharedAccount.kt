package app.spendly.api.sharedaccount.domain

import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "shared_accounts")
class SharedAccount(
    name: String,
    createdBy: UUID,
    now: Instant,
) : UuidEntity() {
    @Column(nullable = false)
    var name: String = name
        protected set

    @Column(name = "created_by", nullable = false, updatable = false)
    var createdBy: UUID = createdBy
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set
}

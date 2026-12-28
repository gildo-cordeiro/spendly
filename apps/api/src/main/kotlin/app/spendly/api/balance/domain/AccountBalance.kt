package app.spendly.api.balance.domain

import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.time.Instant
import java.time.LocalDate
import java.util.UUID

@Entity
@Table(name = "account_balances")
class AccountBalance(
    userId: UUID,
    sharedAccountId: UUID?,
    balanceCents: Long,
    setAt: Instant,
    anchorDate: LocalDate,
) : UuidEntity() {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
        protected set

    @Column(name = "balance_cents", nullable = false)
    var balanceCents: Long = balanceCents
        protected set

    @Column(name = "set_at", nullable = false)
    var setAt: Instant = setAt
        protected set

    @Column(name = "anchor_date", nullable = false)
    var anchorDate: LocalDate = anchorDate
        protected set

    fun reset(balanceCents: Long, setAt: Instant, anchorDate: LocalDate) {
        this.balanceCents = balanceCents
        this.setAt = setAt
        this.anchorDate = anchorDate
    }
}

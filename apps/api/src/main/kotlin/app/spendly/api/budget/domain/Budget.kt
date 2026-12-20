package app.spendly.api.budget.domain

import app.spendly.api.config.YearMonthConverter
import jakarta.persistence.Column
import jakarta.persistence.Convert
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.time.YearMonth
import java.util.UUID

@Entity
@Table(name = "budgets")
class Budget(
    userId: UUID,
    month: YearMonth,
    amountCents: Long,
    now: Instant,
    sharedAccountId: UUID? = null,
) {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Convert(converter = YearMonthConverter::class)
    @Column(name = "budget_month", nullable = false, updatable = false)
    var month: YearMonth = month
        protected set

    @Column(name = "amount_cents", nullable = false)
    var amountCents: Long = amountCents
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
        protected set

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    fun changeAmount(newAmountCents: Long, now: Instant) {
        amountCents = newAmountCents
        updatedAt = now
    }
}

package app.spendly.api.recurring.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

@Entity
@Table(name = "recurring_expenses")
class RecurringExpense(
    userId: UUID,
    details: RecurringExpenseDetails,
    now: Instant,
    sharedAccountId: UUID? = null,
) {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
        protected set

    @Column(name = "category_id", nullable = false)
    var categoryId: UUID = details.categoryId
        protected set

    @Column(nullable = false)
    var description: String = details.description
        protected set

    @Column(name = "amount_cents", nullable = false)
    var amountCents: Long = details.amountCents
        protected set

    @Column(name = "day_of_month", nullable = false)
    var dayOfMonth: Int = details.dayOfMonth
        protected set

    @Column(nullable = false)
    var active: Boolean = true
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

    fun update(details: RecurringExpenseDetails, now: Instant) {
        categoryId = details.categoryId
        description = details.description
        amountCents = details.amountCents
        dayOfMonth = details.dayOfMonth
        updatedAt = now
    }

    fun setActive(value: Boolean, now: Instant) {
        active = value
        updatedAt = now
    }

    fun dueDateIn(month: YearMonth): LocalDate = month.atDay(minOf(dayOfMonth, month.lengthOfMonth()))
}

data class RecurringExpenseDetails(
    val description: String,
    val amountCents: Long,
    val categoryId: UUID,
    val dayOfMonth: Int,
)

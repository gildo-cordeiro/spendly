package app.spendly.api.recurring.domain

import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

@Entity
@Table(name = "recurring_incomes")
class RecurringIncome(
    userId: UUID,
    details: RecurringIncomeDetails,
    now: Instant,
    firstMonth: YearMonth,
    sharedAccountId: UUID? = null,
) : UuidEntity() {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
        protected set

    @Column(name = "category_id")
    var categoryId: UUID? = details.categoryId
        protected set

    @Column(nullable = false)
    var description: String = details.description
        protected set

    @Column(name = "amount_cents", nullable = false)
    var amountCents: Long = details.amountCents
        protected set

    @Column(name = "last_generated_month", nullable = false)
    var lastGeneratedMonth: LocalDate = firstMonth.atDay(1)
        protected set

    @Column(name = "day_of_month", nullable = false)
    var dayOfMonth: Int = details.dayOfMonth
        protected set

    @Column(name = "end_month")
    var endMonth: LocalDate? = details.endMonth?.atDay(1)
        protected set

    @Column(nullable = false)
    var active: Boolean = true
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    fun update(details: RecurringIncomeDetails, now: Instant) {
        categoryId = details.categoryId
        description = details.description
        amountCents = details.amountCents
        dayOfMonth = details.dayOfMonth
        endMonth = details.endMonth?.atDay(1)
        updatedAt = now
    }

    fun markGenerated(month: YearMonth, now: Instant) {
        lastGeneratedMonth = month.atDay(1)
        updatedAt = now
    }

    fun nextMonthToGenerate(): YearMonth = YearMonth.from(lastGeneratedMonth).plusMonths(1)

    fun deactivate(now: Instant) {
        active = false
        updatedAt = now
    }

    fun coversMonth(month: YearMonth): Boolean = endMonth?.let { month <= YearMonth.from(it) } ?: true

    fun dueDateIn(month: YearMonth): LocalDate = month.atDay(minOf(dayOfMonth, month.lengthOfMonth()))
}

data class RecurringIncomeDetails(
    val description: String,
    val amountCents: Long,
    val categoryId: UUID?,
    val dayOfMonth: Int,
    val endMonth: YearMonth? = null,
)

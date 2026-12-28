package app.spendly.api.income.domain

import app.spendly.api.config.YearMonthConverter
import app.spendly.api.persistence.UuidEntity
import app.spendly.api.recurring.domain.RecurringScope
import jakarta.persistence.Column
import jakarta.persistence.Convert
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

@Entity
@Table(name = "incomes")
class Income(
    userId: UUID,
    details: IncomeDetails,
    now: Instant,
    sharedAccountId: UUID? = null,
) : UuidEntity() {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(nullable = false)
    var description: String = details.description
        protected set

    @Column(name = "amount_cents", nullable = false)
    var amountCents: Long = details.amountCents
        protected set

    @Column(name = "income_date", nullable = false)
    var date: LocalDate = details.date
        protected set

    @Convert(converter = YearMonthConverter::class)
    @Column(name = "reference_month", nullable = false)
    var referenceMonth: YearMonth = details.referenceMonth
        protected set

    @Column(name = "category_id")
    var categoryId: UUID? = details.categoryId
        protected set

    @Column(name = "recurring_income_id")
    var recurringIncomeId: UUID? = null
        protected set

    @Column(name = "received_on")
    var receivedOn: LocalDate? = null
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    fun linkToRecurring(recurringIncomeId: UUID?) {
        this.recurringIncomeId = recurringIncomeId
    }

    fun markReceived(on: LocalDate) {
        if (date.isAfter(on) && receivedOn == null) receivedOn = on
    }

    fun update(details: IncomeDetails, now: Instant) {
        description = details.description
        amountCents = details.amountCents
        if (details.date != date) receivedOn = null
        date = details.date
        referenceMonth = details.referenceMonth
        categoryId = details.categoryId
        updatedAt = now
    }
}

data class IncomeDetails(
    val description: String,
    val amountCents: Long,
    val date: LocalDate,
    val referenceMonth: YearMonth,
    val categoryId: UUID? = null,
    val recurring: Boolean? = null,
    val recurringScope: RecurringScope? = null,
    val recurringUntil: YearMonth? = null,
)

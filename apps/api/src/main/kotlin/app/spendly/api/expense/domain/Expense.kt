package app.spendly.api.expense.domain

import app.spendly.api.persistence.UuidEntity
import app.spendly.api.recurring.domain.RecurringScope
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.Table
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

@Entity
@Table(name = "expenses")
class Expense(
    registeredBy: UUID,
    details: ExpenseDetails,
    now: Instant,
    sharedAccountId: UUID? = null,
) : UuidEntity() {
    @Column(name = "registered_by", nullable = false, updatable = false)
    var registeredBy: UUID = registeredBy
        protected set

    @Column(name = "paid_by", nullable = false)
    var paidBy: UUID = details.paidBy ?: registeredBy
        protected set

    @Column(name = "category_id", nullable = false)
    var categoryId: UUID = details.categoryId
        protected set

    @Column(nullable = false)
    var description: String = details.description
        protected set

    @Column(length = 500)
    var note: String? = details.note?.ifEmpty { null }
        protected set

    @Column(name = "amount_cents", nullable = false)
    var amountCents: Long = details.amountCents
        protected set

    @Enumerated(EnumType.STRING)
    @Column(name = "payment_method", nullable = false)
    var paymentMethod: PaymentMethod = details.paymentMethod
        protected set

    @Column(name = "expense_date", nullable = false)
    var date: LocalDate = details.date
        protected set

    @Column(name = "installment_count", nullable = false)
    var installmentCount: Int = details.installmentCount
        protected set

    @Column(name = "first_installment_number", nullable = false)
    var firstInstallmentNumber: Int = details.firstInstallmentNumber
        protected set

    @Column(name = "card_id")
    var cardId: UUID? = details.cardId
        protected set

    @Column(name = "shared_account_id")
    var sharedAccountId: UUID? = sharedAccountId
        protected set

    @Column(name = "recurring_expense_id")
    var recurringExpenseId: UUID? = null
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    fun linkToRecurring(recurringExpenseId: UUID?) {
        this.recurringExpenseId = recurringExpenseId
    }

    fun moveTo(sharedAccountId: UUID?, categoryId: UUID, cardId: UUID?, now: Instant) {
        this.sharedAccountId = sharedAccountId
        paidBy = registeredBy
        this.categoryId = categoryId
        this.cardId = cardId
        updatedAt = now
    }

    fun update(details: ExpenseDetails, now: Instant) {
        details.paidBy?.let { paidBy = it }
        categoryId = details.categoryId
        description = details.description
        details.note?.let { note = it.ifEmpty { null } }
        amountCents = details.amountCents
        paymentMethod = details.paymentMethod
        date = details.date
        installmentCount = details.installmentCount
        firstInstallmentNumber = details.firstInstallmentNumber
        cardId = details.cardId
        updatedAt = now
    }
}

data class ExpenseDetails(
    val description: String,
    val amountCents: Long,
    val categoryId: UUID,
    val paymentMethod: PaymentMethod,
    val date: LocalDate,
    val installmentCount: Int,
    val recurring: Boolean? = null,
    val cardId: UUID? = null,
    val recurringScope: RecurringScope? = null,
    val firstInstallmentNumber: Int = 1,
    val recurringUntil: YearMonth? = null,
    val paidBy: UUID? = null,
    val note: String? = null,
    val paid: Boolean? = null,
)

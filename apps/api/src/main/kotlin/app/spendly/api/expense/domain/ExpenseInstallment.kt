package app.spendly.api.expense.domain

import app.spendly.api.expense.service.PlannedInstallment
import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.time.Instant
import java.time.LocalDate
import java.util.UUID

@Entity
@Table(name = "expense_installments")
class ExpenseInstallment(
    expenseId: UUID,
    planned: PlannedInstallment,
) : UuidEntity() {
    @Column(name = "expense_id", nullable = false, updatable = false)
    var expenseId: UUID = expenseId
        protected set

    @Column(nullable = false, updatable = false)
    var number: Int = planned.number
        protected set

    @Column(name = "amount_cents", nullable = false, updatable = false)
    var amountCents: Long = planned.amountCents
        protected set

    @Column(name = "due_date", nullable = false, updatable = false)
    var dueDate: LocalDate = planned.dueDate
        protected set

    @Column(name = "paid_at")
    var paidAt: Instant? = null
        protected set

    @Column(name = "paid_with_invoice", nullable = false)
    var paidWithInvoice: Boolean = false
        protected set

    val isPaid: Boolean
        get() = paidAt != null

    fun markPaid(now: Instant) {
        if (paidAt == null) paidAt = now
    }

    fun markPaidWithInvoice(now: Instant): Boolean {
        if (paidAt != null) return false
        paidAt = now
        paidWithInvoice = true
        return true
    }

    fun markPendingIfPaidWithInvoice(): Boolean {
        if (!paidWithInvoice) return false
        markPending()
        return true
    }

    fun markPending() {
        paidAt = null
        paidWithInvoice = false
    }
}

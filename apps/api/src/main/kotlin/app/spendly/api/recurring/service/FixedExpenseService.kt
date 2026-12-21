package app.spendly.api.recurring.service

import app.spendly.api.config.UserTimeZone
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseDetails
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.expense.service.InstallmentPlan
import app.spendly.api.recurring.domain.RecurringExpense
import app.spendly.api.recurring.domain.RecurringExpenseDetails
import app.spendly.api.recurring.repository.RecurringExpenseRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.YearMonth
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Propagation
import org.springframework.transaction.annotation.Transactional

@Service
class FixedExpenseService(
    private val recurring: RecurringExpenseRepository,
    private val expenses: ExpenseRepository,
    private val installments: ExpenseInstallmentRepository,
) {

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    fun generateDue(owner: Ownership) {
        val current = YearMonth.now(UserTimeZone.zone)
        val now = Instant.now()
        recurring.findDueForGeneration(owner, current.atDay(1)).forEach { fixed ->
            generateMonths(fixed, current, owner, now)
            fixed.markGenerated(current, now)
        }
    }

    @Transactional
    fun sync(owner: Ownership, expense: Expense, fixed: Boolean) {
        val linked = expense.recurringExpenseId?.let { recurring.findOwned(it, owner) }
        when {
            fixed && expense.installmentCount != 1 -> throw ApiException(ErrorCode.INVALID_INSTALLMENTS)
            fixed && linked != null -> linked.update(detailsOf(expense, linked), Instant.now())
            fixed -> link(owner, expense)
            linked != null -> stop(linked, expense)
        }
    }

    @Transactional
    fun afterDelete(expense: Expense) {
        val id = expense.recurringExpenseId ?: return
        if (!expenses.existsByRecurringExpenseId(id)) {
            recurring.findById(id).ifPresent { it.setActive(false, Instant.now()) }
        }
    }

    private fun generateMonths(fixed: RecurringExpense, current: YearMonth, owner: Ownership, now: Instant) {
        var month = fixed.nextMonthToGenerate()
        while (month <= current) {
            val details = ExpenseDetails(
                description = fixed.description,
                amountCents = fixed.amountCents,
                categoryId = fixed.categoryId,
                paymentMethod = fixed.paymentMethod,
                date = fixed.dueDateIn(month),
                installmentCount = 1,
            )
            val expense = Expense(fixed.userId, details, now, owner.sharedAccountId)
            expense.linkToRecurring(fixed.id)
            expenses.save(expense)
            installments.saveAll(
                InstallmentPlan.of(expense.amountCents, 1, expense.date).map { ExpenseInstallment(expense.id, it) },
            )
            month = month.plusMonths(1)
        }
    }

    private fun link(owner: Ownership, expense: Expense) {
        val details = RecurringExpenseDetails(
            description = expense.description,
            amountCents = expense.amountCents,
            categoryId = expense.categoryId,
            paymentMethod = expense.paymentMethod,
            dayOfMonth = expense.date.dayOfMonth,
        )
        val saved = recurring.save(
            RecurringExpense(expense.registeredBy, details, Instant.now(), YearMonth.from(expense.date), owner.sharedAccountId),
        )
        expense.linkToRecurring(saved.id)
    }

    private fun stop(fixed: RecurringExpense, expense: Expense) {
        fixed.setActive(false, Instant.now())
        expenses.unlinkRecurring(fixed.id)
        expense.linkToRecurring(null)
    }

    private fun detailsOf(expense: Expense, fixed: RecurringExpense): RecurringExpenseDetails {
        val sameDay = expense.date.dayOfMonth == fixed.dueDateIn(YearMonth.from(expense.date)).dayOfMonth
        return RecurringExpenseDetails(
            description = expense.description,
            amountCents = expense.amountCents,
            categoryId = expense.categoryId,
            paymentMethod = expense.paymentMethod,
            dayOfMonth = if (sameDay) fixed.dayOfMonth else expense.date.dayOfMonth,
        )
    }
}

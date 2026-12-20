package app.spendly.api.expense.service

import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.config.UserTimeZone
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseDetails
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.domain.ExpenseScope
import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.expense.repository.ExpenseFilters
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.domain.Sort
import org.springframework.data.jpa.domain.Specification
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

data class MonthlyExpense(val expense: Expense, val installment: ExpenseInstallment)

@Service
class ExpenseService(
    private val expenses: ExpenseRepository,
    private val installments: ExpenseInstallmentRepository,
    private val categories: CategoryRepository,
) {

    @Transactional(readOnly = true)
    fun list(
        userId: UUID,
        month: YearMonth,
        categoryId: UUID?,
        paymentMethod: PaymentMethod?,
        scope: ExpenseScope?,
    ): List<MonthlyExpense> {
        val dueInMonth = installments.findDueBetween(userId, month.atDay(1), month.atEndOfMonth())
            .associateBy { it.expenseId }
        if (dueInMonth.isEmpty()) return emptyList()
        val filters = listOfNotNull(
            ExpenseFilters.registeredBy(userId),
            ExpenseFilters.ids(dueInMonth.keys),
            categoryId?.let(ExpenseFilters::category),
            paymentMethod?.let(ExpenseFilters::paymentMethod),
            scope?.let(ExpenseFilters::scope),
        )
        return expenses.findAll(Specification.allOf(filters), NEWEST_FIRST)
            .map { MonthlyExpense(it, dueInMonth.getValue(it.id)) }
    }

    @Transactional(readOnly = true)
    fun daily(userId: UUID, date: LocalDate): List<MonthlyExpense> {
        val dueOnDate = installments.findDueBetween(userId, date, date).associateBy { it.expenseId }
        val registeredIds = expenses.findIdsRegisteredBetween(
            userId,
            date.atStartOfDay(UserTimeZone.zone).toInstant(),
            date.plusDays(1).atStartOfDay(UserTimeZone.zone).toInstant(),
        )
        val firstInstallments = installments.findByExpenseIdInAndNumber(registeredIds - dueOnDate.keys, 1)
            .associateBy { it.expenseId }
        val installmentOf = dueOnDate + firstInstallments
        if (installmentOf.isEmpty()) return emptyList()
        val filters = Specification.allOf(ExpenseFilters.registeredBy(userId), ExpenseFilters.ids(installmentOf.keys))
        return expenses.findAll(filters, NEWEST_FIRST).map { MonthlyExpense(it, installmentOf.getValue(it.id)) }
    }

    @Transactional(readOnly = true)
    fun get(userId: UUID, id: UUID): Expense = find(userId, id)

    @Transactional
    fun create(userId: UUID, details: ExpenseDetails): Expense {
        ensureUsableCategory(userId, details.categoryId, current = null)
        ensureInstallmentsCoverAmount(details)
        val expense = expenses.save(Expense(userId, details, Instant.now()))
        createInstallments(expense)
        return expense
    }

    @Transactional
    fun update(userId: UUID, id: UUID, details: ExpenseDetails): Expense {
        val expense = findForUpdate(userId, id)
        ensureUsableCategory(userId, details.categoryId, current = expense.categoryId)
        ensureInstallmentsCoverAmount(details)
        val replanned = expense.amountCents != details.amountCents ||
            expense.date != details.date ||
            expense.installmentCount != details.installmentCount
        if (replanned) {
            ensureNoPaidInstallment(expense)
            installments.deleteByExpenseId(expense.id)
            installments.flush()
        }
        expense.update(details, Instant.now())
        if (replanned) createInstallments(expense)
        return expense
    }

    @Transactional
    fun delete(userId: UUID, id: UUID) {
        val expense = findForUpdate(userId, id)
        ensureNoPaidInstallment(expense)
        installments.deleteByExpenseId(expense.id)
        expenses.delete(expense)
    }

    @Transactional
    fun markInstallment(userId: UUID, id: UUID, number: Int, paid: Boolean): Expense {
        val expense = findForUpdate(userId, id)
        val installment = installments.findByExpenseIdAndNumber(expense.id, number)
            ?: throw ApiException(ErrorCode.NOT_FOUND)
        if (paid) installment.markPaid(Instant.now()) else installment.markPending()
        return expense
    }

    private fun createInstallments(expense: Expense) {
        installments.saveAll(
            InstallmentPlan.of(expense.amountCents, expense.installmentCount, expense.date)
                .map { ExpenseInstallment(expense.id, it) },
        )
    }

    private fun find(userId: UUID, id: UUID): Expense =
        expenses.findByIdAndRegisteredBy(id, userId) ?: throw ApiException(ErrorCode.NOT_FOUND)

    private fun findForUpdate(userId: UUID, id: UUID): Expense =
        expenses.findForUpdate(id, userId) ?: throw ApiException(ErrorCode.NOT_FOUND)

    private fun ensureUsableCategory(userId: UUID, categoryId: UUID, current: UUID?) {
        val category = categories.findByIdAndUserId(categoryId, userId)
            ?: throw ApiException(ErrorCode.INVALID_CATEGORY)
        if (category.isArchived && category.id != current) throw ApiException(ErrorCode.INVALID_CATEGORY)
    }

    private fun ensureInstallmentsCoverAmount(details: ExpenseDetails) {
        if (details.amountCents < details.installmentCount) throw ApiException(ErrorCode.INVALID_INSTALLMENTS)
    }

    private fun ensureNoPaidInstallment(expense: Expense) {
        if (installments.existsByExpenseIdAndPaidAtIsNotNull(expense.id)) {
            throw ApiException(ErrorCode.EXPENSE_HAS_PAID_INSTALLMENTS)
        }
    }

    private companion object {
        val NEWEST_FIRST: Sort = Sort.by(Sort.Order.desc("date"), Sort.Order.desc("createdAt"))
    }
}

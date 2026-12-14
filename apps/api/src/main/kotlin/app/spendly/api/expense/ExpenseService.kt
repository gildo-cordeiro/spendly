package app.spendly.api.expense

import app.spendly.api.category.CategoryRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.domain.Sort
import org.springframework.data.jpa.domain.Specification
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class ExpenseService(
    private val expenses: ExpenseRepository,
    private val categories: CategoryRepository,
) {

    @Transactional(readOnly = true)
    fun list(
        userId: UUID,
        month: YearMonth,
        categoryId: UUID?,
        paymentMethod: PaymentMethod?,
        scope: ExpenseScope?,
    ): List<Expense> {
        val filters = listOfNotNull(
            ExpenseFilters.registeredBy(userId),
            ExpenseFilters.between(month.atDay(1), month.atEndOfMonth()),
            categoryId?.let(ExpenseFilters::category),
            paymentMethod?.let(ExpenseFilters::paymentMethod),
            scope?.let(ExpenseFilters::scope),
        )
        val newestFirst = Sort.by(Sort.Order.desc("date"), Sort.Order.desc("createdAt"))
        return expenses.findAll(Specification.allOf(filters), newestFirst)
    }

    @Transactional(readOnly = true)
    fun get(userId: UUID, id: UUID): Expense = find(userId, id)

    @Transactional
    fun create(userId: UUID, details: ExpenseDetails): Expense {
        ensureUsableCategory(userId, details.categoryId, current = null)
        return expenses.save(Expense(userId, details, Instant.now()))
    }

    @Transactional
    fun update(userId: UUID, id: UUID, details: ExpenseDetails): Expense {
        val expense = find(userId, id)
        ensureUsableCategory(userId, details.categoryId, current = expense.categoryId)
        expense.update(details, Instant.now())
        return expense
    }

    @Transactional
    fun delete(userId: UUID, id: UUID) {
        expenses.delete(find(userId, id))
    }

    private fun find(userId: UUID, id: UUID): Expense =
        expenses.findByIdAndRegisteredBy(id, userId) ?: throw ApiException(ErrorCode.NOT_FOUND)

    private fun ensureUsableCategory(userId: UUID, categoryId: UUID, current: UUID?) {
        val category = categories.findByIdAndUserId(categoryId, userId)
            ?: throw ApiException(ErrorCode.INVALID_CATEGORY)
        if (category.isArchived && category.id != current) throw ApiException(ErrorCode.INVALID_CATEGORY)
    }
}

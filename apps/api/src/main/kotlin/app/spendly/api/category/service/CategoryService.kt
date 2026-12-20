package app.spendly.api.category.service

import app.spendly.api.category.domain.Category
import app.spendly.api.category.domain.CategoryDetails
import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.ExpenseScope
import app.spendly.api.expense.repository.ExpenseRepository
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.springframework.dao.DataIntegrityViolationException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val ACTIVE_NAME_UNIQUE_INDEX = "categories_user_active_name_key"
private const val EXPENSE_CATEGORY_FK = "expenses_category_id_fkey"

@Service
class CategoryService(
    private val categories: CategoryRepository,
    private val expenses: ExpenseRepository,
) {

    @Transactional
    fun createDefaults(userId: UUID, now: Instant) {
        categories.saveAll(DEFAULT_CATEGORIES.map { Category(userId, it, now) })
    }

    @Transactional(readOnly = true)
    fun list(userId: UUID, includeArchived: Boolean): List<Category> =
        if (includeArchived) categories.findAllOfUser(userId) else categories.findActiveOfUser(userId)

    @Transactional(readOnly = true)
    fun get(userId: UUID, id: UUID): Category = find(userId, id)

    @Transactional
    fun create(userId: UUID, details: CategoryDetails): Category {
        ensureNameAvailable(userId, details.name, exceptId = null)
        return saveChecked { categories.saveAndFlush(Category(userId, details, Instant.now())) }
    }

    @Transactional
    fun update(userId: UUID, id: UUID, details: CategoryDetails): Category {
        val category = find(userId, id)
        if (!category.isArchived) ensureNameAvailable(userId, details.name, exceptId = id)
        category.update(details, Instant.now())
        return saveChecked { categories.saveAndFlush(category) }
    }

    @Transactional
    fun archive(userId: UUID, id: UUID): Category = find(userId, id).apply { archive(Instant.now()) }

    @Transactional
    fun unarchive(userId: UUID, id: UUID): Category {
        val category = find(userId, id)
        if (category.isArchived) ensureNameAvailable(userId, category.name, exceptId = id)
        category.unarchive(Instant.now())
        return saveChecked { categories.saveAndFlush(category) }
    }

    @Transactional
    fun delete(userId: UUID, id: UUID, moveExpensesTo: UUID?) {
        val category = find(userId, id)
        if (moveExpensesTo != null) {
            val target = categories.findByIdAndUserId(moveExpensesTo, userId)
            if (target == null || target.isArchived || target.id == category.id) {
                throw ApiException(ErrorCode.INVALID_CATEGORY)
            }
            expenses.moveCategory(category.id, target.id, Instant.now())
        } else if (expenses.existsByCategoryId(category.id)) {
            throw ApiException(ErrorCode.CATEGORY_IN_USE)
        }
        try {
            categories.delete(category)
            categories.flush()
        } catch (e: DataIntegrityViolationException) {
            if (e.violates(EXPENSE_CATEGORY_FK)) throw ApiException(ErrorCode.CATEGORY_IN_USE)
            throw e
        }
    }

    @Transactional(readOnly = true)
    fun spending(userId: UUID, month: YearMonth, scope: ExpenseScope?): List<CategorySpending> {
        val scopes = scope?.let(::listOf) ?: ExpenseScope.entries
        val totals = expenses.totalsByCategory(userId, month.atDay(1), month.atEndOfMonth(), scopes)
        val categoriesById = categories.findAllById(totals.map { it.categoryId }).associateBy { it.id }
        return totals
            .map { CategorySpending(categoriesById.getValue(it.categoryId), it.totalCents) }
            .sortedWith(compareByDescending<CategorySpending> { it.totalCents }.thenBy { it.category.name.lowercase() })
    }

    private fun find(userId: UUID, id: UUID): Category =
        categories.findByIdAndUserId(id, userId) ?: throw ApiException(ErrorCode.NOT_FOUND)

    private fun ensureNameAvailable(userId: UUID, name: String, exceptId: UUID?) {
        val taken = if (exceptId == null) {
            categories.existsActiveName(userId, name)
        } else {
            categories.existsActiveNameExcept(userId, name, exceptId)
        }
        if (taken) {
            throw ApiException(ErrorCode.CATEGORY_NAME_TAKEN)
        }
    }

    private fun saveChecked(save: () -> Category): Category =
        try {
            save()
        } catch (e: DataIntegrityViolationException) {
            if (e.violates(ACTIVE_NAME_UNIQUE_INDEX)) {
                throw ApiException(ErrorCode.CATEGORY_NAME_TAKEN)
            }
            throw e
        }

    private fun DataIntegrityViolationException.violates(constraint: String): Boolean =
        mostSpecificCause.message.orEmpty().contains(constraint)
}

data class CategorySpending(val category: Category, val totalCents: Long)

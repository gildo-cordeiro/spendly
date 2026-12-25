package app.spendly.api.category.service

import app.spendly.api.category.domain.Category
import app.spendly.api.category.domain.CategoryDetails
import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.notification.service.CategoryLimitAlerter
import app.spendly.api.recurring.repository.RecurringExpenseRepository
import app.spendly.api.recurring.repository.RecurringIncomeRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import kotlin.math.abs
import org.springframework.dao.DataIntegrityViolationException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private val ACTIVE_NAME_UNIQUE_INDEXES = listOf("categories_user_active_name_key", "categories_shared_active_name_key")
private const val EXPENSE_CATEGORY_FK = "expenses_category_id_fkey"
private const val FIXED_EXPENSE_CATEGORY_FK = "recurring_expenses_category_id_fkey"

@Service
class CategoryService(
    private val categories: CategoryRepository,
    private val expenses: ExpenseRepository,
    private val incomes: IncomeRepository,
    private val fixedExpenses: RecurringExpenseRepository,
    private val fixedIncomes: RecurringIncomeRepository,
    private val limitAlerts: CategoryLimitAlerter,
) {

    @Transactional
    fun createDefaults(owner: Ownership, now: Instant) {
        val defaults = DEFAULT_CATEGORIES + DEFAULT_INCOME_CATEGORIES
        categories.saveAll(defaults.map { Category(owner.userId, it, now, owner.sharedAccountId) })
    }

    @Transactional(readOnly = true)
    fun list(owner: Ownership, includeArchived: Boolean, kind: CategoryKind): List<Category> =
        if (includeArchived) categories.findAllOwned(owner, kind) else categories.findActiveOwned(owner, kind)

    @Transactional(readOnly = true)
    fun get(owner: Ownership, id: UUID): Category = find(owner, id)

    @Transactional
    fun create(owner: Ownership, details: CategoryDetails): Category {
        ensureNameAvailable(owner, details.name, details.kind, exceptId = null)
        return saveChecked {
            categories.saveAndFlush(Category(owner.userId, details, Instant.now(), owner.sharedAccountId))
        }
    }

    @Transactional
    fun update(owner: Ownership, id: UUID, details: CategoryDetails): Category {
        val category = find(owner, id)
        if (!category.isArchived) ensureNameAvailable(owner, details.name, category.kind, exceptId = id)
        val limitChanged = category.monthlyLimitCents != details.monthlyLimitCents
        category.update(details, Instant.now())
        val saved = saveChecked { categories.saveAndFlush(category) }
        if (limitChanged) {
            limitAlerts.reset(saved.id)
            limitAlerts.checkAfterCommit(saved.id)
        }
        return saved
    }

    @Transactional
    fun archive(owner: Ownership, id: UUID): Category = find(owner, id).apply { archive(Instant.now()) }

    @Transactional
    fun unarchive(owner: Ownership, id: UUID): Category {
        val category = find(owner, id)
        if (category.isArchived) ensureNameAvailable(owner, category.name, category.kind, exceptId = id)
        category.unarchive(Instant.now())
        return saveChecked { categories.saveAndFlush(category) }
    }

    @Transactional
    fun delete(owner: Ownership, id: UUID, moveExpensesTo: UUID?) {
        val category = find(owner, id)
        if (category.kind == CategoryKind.INCOME) {
            if (moveExpensesTo != null) throw ApiException(ErrorCode.INVALID_CATEGORY)
            if (incomes.existsByCategoryId(category.id) || fixedIncomes.existsByCategoryId(category.id)) throw ApiException(ErrorCode.CATEGORY_IN_USE)
        } else if (moveExpensesTo != null) {
            val target = categories.findOwned(moveExpensesTo, owner)
            if (target == null || target.isArchived || target.id == category.id || target.kind != category.kind) {
                throw ApiException(ErrorCode.INVALID_CATEGORY)
            }
            expenses.moveCategory(category.id, target.id, Instant.now())
            fixedExpenses.moveCategory(category.id, target.id, Instant.now())
        } else if (expenses.existsByCategoryId(category.id)) {
            throw ApiException(ErrorCode.CATEGORY_IN_USE)
        }
        try {
            categories.delete(category)
            categories.flush()
        } catch (e: DataIntegrityViolationException) {
            if (e.violates(EXPENSE_CATEGORY_FK) || e.violates(FIXED_EXPENSE_CATEGORY_FK)) throw ApiException(ErrorCode.CATEGORY_IN_USE)
            throw e
        }
    }

    @Transactional(readOnly = true)
    fun spending(owner: Ownership, month: YearMonth): List<CategorySpending> {
        val totals = expenses.totalsByCategory(owner, month.atDay(1), month.atEndOfMonth())
        val categoriesById = categories.findAllById(totals.map { it.categoryId }).associateBy { it.id }
        val spent = totals.map { CategorySpending(categoriesById.getValue(it.categoryId), it.totalCents) }
        val limitedWithoutSpending = categories.findActiveOwned(owner, CategoryKind.EXPENSE)
            .filter { it.monthlyLimitCents != null && it.id !in categoriesById }
            .map { CategorySpending(it, 0) }
        return (spent + limitedWithoutSpending)
            .sortedWith(compareByDescending<CategorySpending> { it.totalCents }.thenBy { it.category.name.lowercase() })
    }

    @Transactional(readOnly = true)
    fun comparison(owner: Ownership, month: YearMonth): CategoryComparison {
        val previousMonth = month.minusMonths(1)
        val current = totalsOf(owner, month)
        val previous = totalsOf(owner, previousMonth)
        val ids = current.keys + previous.keys
        val categoriesById = categories.findAllById(ids).associateBy { it.id }
        val items = ids.map {
            CategoryChange(categoriesById.getValue(it), current[it] ?: 0, previous[it] ?: 0)
        }.sortedWith(
            compareByDescending<CategoryChange> { abs(it.differenceCents) }.thenBy { it.category.name.lowercase() },
        )
        return CategoryComparison(
            month = month,
            previousMonth = previousMonth,
            totalCents = current.values.sum(),
            previousTotalCents = previous.values.sum(),
            items = items,
        )
    }

    private fun totalsOf(owner: Ownership, month: YearMonth): Map<UUID, Long> =
        expenses.totalsByCategory(owner, month.atDay(1), month.atEndOfMonth()).associate { it.categoryId to it.totalCents }

    private fun find(owner: Ownership, id: UUID): Category =
        categories.findOwned(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)

    private fun ensureNameAvailable(owner: Ownership, name: String, kind: CategoryKind, exceptId: UUID?) {
        val taken = if (exceptId == null) {
            categories.existsActiveName(owner, name, kind)
        } else {
            categories.existsActiveNameExcept(owner, name, kind, exceptId)
        }
        if (taken) {
            throw ApiException(ErrorCode.CATEGORY_NAME_TAKEN)
        }
    }

    private fun saveChecked(save: () -> Category): Category =
        try {
            save()
        } catch (e: DataIntegrityViolationException) {
            if (ACTIVE_NAME_UNIQUE_INDEXES.any { e.violates(it) }) {
                throw ApiException(ErrorCode.CATEGORY_NAME_TAKEN)
            }
            throw e
        }

    private fun DataIntegrityViolationException.violates(constraint: String): Boolean =
        mostSpecificCause.message.orEmpty().contains(constraint)
}

enum class LimitStatus { ON_TRACK, NEAR_LIMIT, EXCEEDED }

data class LimitUsage(
    val limitCents: Long,
    val usedBasisPoints: Long,
    val remainingCents: Long,
    val status: LimitStatus,
) {
    companion object {
        const val NEAR_LIMIT_BASIS_POINTS = 8_000L
        const val FULL_BASIS_POINTS = 10_000L

        fun of(limitCents: Long?, usedCents: Long): LimitUsage? {
            if (limitCents == null || limitCents <= 0) return null
            val usedBasisPoints = usedCents * FULL_BASIS_POINTS / limitCents
            val status = when {
                usedCents > limitCents -> LimitStatus.EXCEEDED
                usedBasisPoints >= NEAR_LIMIT_BASIS_POINTS -> LimitStatus.NEAR_LIMIT
                else -> LimitStatus.ON_TRACK
            }
            return LimitUsage(limitCents, usedBasisPoints, limitCents - usedCents, status)
        }
    }
}

data class CategorySpending(val category: Category, val totalCents: Long) {
    val limit: LimitUsage? get() = LimitUsage.of(category.monthlyLimitCents, totalCents)
}

enum class ChangeTrend { UP, DOWN, SAME, NEW, NONE }

data class CategoryChange(val category: Category, val totalCents: Long, val previousTotalCents: Long) {
    val differenceCents: Long get() = totalCents - previousTotalCents
    val changeBasisPoints: Long? get() = ChangeCalculator.basisPoints(previousTotalCents, totalCents)
    val trend: ChangeTrend
        get() = when {
            previousTotalCents == 0L && totalCents > 0 -> ChangeTrend.NEW
            totalCents == 0L && previousTotalCents > 0 -> ChangeTrend.NONE
            differenceCents > 0 -> ChangeTrend.UP
            differenceCents < 0 -> ChangeTrend.DOWN
            else -> ChangeTrend.SAME
        }
}

data class CategoryComparison(
    val month: YearMonth,
    val previousMonth: YearMonth,
    val totalCents: Long,
    val previousTotalCents: Long,
    val items: List<CategoryChange>,
) {
    val differenceCents: Long get() = totalCents - previousTotalCents
    val changeBasisPoints: Long? get() = ChangeCalculator.basisPoints(previousTotalCents, totalCents)
    val biggestIncrease: CategoryChange?
        get() = items.filter { it.previousTotalCents > 0 && it.differenceCents > 0 }.maxByOrNull { it.differenceCents }
    val biggestDecrease: CategoryChange?
        get() = items.filter { it.previousTotalCents > 0 && it.differenceCents < 0 }.minByOrNull { it.differenceCents }
}

internal object ChangeCalculator {
    fun basisPoints(previous: Long, current: Long): Long? {
        if (previous <= 0) return null
        val scaled = (current - previous) * 10_000
        return (scaled + if (scaled >= 0) previous / 2 else -(previous / 2)) / previous
    }
}

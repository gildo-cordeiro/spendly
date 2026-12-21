package app.spendly.api.recurring.service

import app.spendly.api.category.domain.Category
import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.recurring.domain.RecurringExpense
import app.spendly.api.recurring.domain.RecurringExpenseDetails
import app.spendly.api.recurring.repository.RecurringExpenseRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

data class RecurringView(val expense: RecurringExpense, val category: Category)

@Service
class RecurringExpenseService(
    private val recurring: RecurringExpenseRepository,
    private val categories: CategoryRepository,
) {

    @Transactional(readOnly = true)
    fun list(owner: Ownership, includeInactive: Boolean): List<RecurringView> =
        views(recurring.findOfOwner(owner, includeInactive))

    @Transactional(readOnly = true)
    fun get(owner: Ownership, id: UUID): RecurringView = views(listOf(find(owner, id))).single()

    @Transactional
    fun create(owner: Ownership, details: RecurringExpenseDetails): RecurringView {
        ensureUsableCategory(owner, details.categoryId, current = null)
        val saved = recurring.save(RecurringExpense(owner.userId, details, Instant.now(), owner.sharedAccountId))
        return views(listOf(saved)).single()
    }

    @Transactional
    fun update(owner: Ownership, id: UUID, details: RecurringExpenseDetails): RecurringView {
        val item = find(owner, id)
        ensureUsableCategory(owner, details.categoryId, current = item.categoryId)
        item.update(details, Instant.now())
        return views(listOf(item)).single()
    }

    @Transactional
    fun setActive(owner: Ownership, id: UUID, active: Boolean): RecurringView {
        val item = find(owner, id)
        item.setActive(active, Instant.now())
        return views(listOf(item)).single()
    }

    private fun views(items: List<RecurringExpense>): List<RecurringView> {
        val byId = categories.findAllById(items.map { it.categoryId }.toSet()).associateBy { it.id }
        return items.map { RecurringView(it, byId.getValue(it.categoryId)) }
    }

    private fun find(owner: Ownership, id: UUID): RecurringExpense =
        recurring.findOwned(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)

    private fun ensureUsableCategory(owner: Ownership, categoryId: UUID, current: UUID?) {
        val category = categories.findOwned(categoryId, owner) ?: throw ApiException(ErrorCode.INVALID_CATEGORY)
        if (category.kind != CategoryKind.EXPENSE || (category.isArchived && category.id != current)) {
            throw ApiException(ErrorCode.INVALID_CATEGORY)
        }
    }
}

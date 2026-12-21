package app.spendly.api.income.service

import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.income.domain.Income
import app.spendly.api.income.domain.IncomeDetails
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class IncomeService(private val incomes: IncomeRepository, private val categories: CategoryRepository) {

    @Transactional(readOnly = true)
    fun list(owner: Ownership, month: YearMonth): List<Income> = incomes.findOfMonth(owner, month)

    @Transactional(readOnly = true)
    fun get(owner: Ownership, id: UUID): Income = find(owner, id)

    @Transactional
    fun create(owner: Ownership, details: IncomeDetails): Income {
        ensureUsableCategory(owner, details.categoryId, current = null)
        return incomes.save(Income(owner.userId, details, Instant.now(), owner.sharedAccountId))
    }

    @Transactional
    fun update(owner: Ownership, id: UUID, details: IncomeDetails): Income {
        val income = find(owner, id)
        ensureUsableCategory(owner, details.categoryId, current = income.categoryId)
        return income.also { it.update(details, Instant.now()) }
    }

    @Transactional
    fun delete(owner: Ownership, id: UUID) {
        incomes.delete(find(owner, id))
    }

    private fun ensureUsableCategory(owner: Ownership, categoryId: UUID?, current: UUID?) {
        if (categoryId == null) return
        val category = categories.findOwned(categoryId, owner) ?: throw ApiException(ErrorCode.INVALID_CATEGORY)
        if (category.kind != CategoryKind.INCOME || (category.isArchived && category.id != current)) {
            throw ApiException(ErrorCode.INVALID_CATEGORY)
        }
    }

    private fun find(owner: Ownership, id: UUID): Income =
        incomes.findOwned(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)
}

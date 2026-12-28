package app.spendly.api.income.service

import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.config.UserTimeZone
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.goal.repository.GoalContributionRepository
import app.spendly.api.income.domain.Income
import app.spendly.api.income.domain.IncomeDetails
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.notification.service.CoupleActivity
import app.spendly.api.notification.service.CoupleActivityRecorder
import app.spendly.api.recurring.service.FixedIncomeService
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class IncomeService(
    private val incomes: IncomeRepository,
    private val categories: CategoryRepository,
    private val fixedIncomes: FixedIncomeService,
    private val coupleActivity: CoupleActivityRecorder,
    private val goalContributions: GoalContributionRepository,
) {

    @Transactional(readOnly = true)
    fun list(owner: Ownership, month: YearMonth): List<Income> = incomes.findOfMonth(owner, month)

    @Transactional(readOnly = true)
    fun get(owner: Ownership, id: UUID): Income = find(owner, id)

    @Transactional
    fun create(owner: Ownership, details: IncomeDetails, announce: Boolean = true): Income {
        ensureUsableCategory(owner, details.categoryId, current = null)
        val income = incomes.save(Income(owner.userId, details, Instant.now(), owner.sharedAccountId))
        fixedIncomes.sync(owner, income, details.recurring, until = details.recurringUntil)
        owner.sharedAccountId?.takeIf { announce }?.let {
            coupleActivity.record(CoupleActivity.IncomeAdded(owner.userId, it, details.description, details.amountCents))
        }
        return income
    }

    @Transactional
    fun update(owner: Ownership, id: UUID, details: IncomeDetails): Income {
        val income = find(owner, id)
        ensureUsableCategory(owner, details.categoryId, current = income.categoryId)
        income.update(details, Instant.now())
        fixedIncomes.sync(owner, income, details.recurring, details.recurringScope, details.recurringUntil)
        return income
    }

    @Transactional
    fun markReceived(owner: Ownership, id: UUID, today: LocalDate = LocalDate.now(UserTimeZone.zone)): Income =
        find(owner, id).also { it.markReceived(today) }

    @Transactional
    fun delete(owner: Ownership, id: UUID) {
        val income = find(owner, id)
        if (goalContributions.existsByIncomeId(income.id)) throw ApiException(ErrorCode.INCOME_LINKED_TO_GOAL)
        incomes.delete(income)
        incomes.flush()
        fixedIncomes.afterDelete(income)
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

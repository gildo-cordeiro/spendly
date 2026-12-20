package app.spendly.api.budget.service

import app.spendly.api.budget.domain.Budget
import app.spendly.api.budget.repository.BudgetRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class BudgetService(private val budgets: BudgetRepository) {

    @Transactional(readOnly = true)
    fun find(owner: Ownership, month: YearMonth): Budget? = budgets.findForMonth(owner, month)

    @Transactional
    fun set(owner: Ownership, month: YearMonth, amountCents: Long): Budget {
        val id = UUID.randomUUID()
        val now = Instant.now()
        val accountId = owner.sharedAccountId
        if (accountId == null) {
            budgets.upsertPersonal(id, owner.userId, month.atDay(1), amountCents, now)
        } else {
            budgets.upsertShared(id, owner.userId, accountId, month.atDay(1), amountCents, now)
        }
        return budgets.findForMonth(owner, month)!!
    }

    @Transactional
    fun repeatPrevious(owner: Ownership, month: YearMonth): Budget {
        val source = budgets.findLatestBefore(owner, month) ?: throw ApiException(ErrorCode.NO_PREVIOUS_BUDGET)
        return set(owner, month, source.amountCents)
    }

    @Transactional
    fun remove(owner: Ownership, month: YearMonth) {
        budgets.delete(budgets.findForMonth(owner, month) ?: throw ApiException(ErrorCode.NOT_FOUND))
    }
}

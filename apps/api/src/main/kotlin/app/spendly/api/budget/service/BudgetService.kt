package app.spendly.api.budget.service

import app.spendly.api.budget.domain.Budget
import app.spendly.api.budget.repository.BudgetRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class BudgetService(private val budgets: BudgetRepository) {

    @Transactional(readOnly = true)
    fun find(userId: UUID, month: YearMonth): Budget? = budgets.findByUserIdAndMonth(userId, month)

    @Transactional
    fun set(userId: UUID, month: YearMonth, amountCents: Long): Budget {
        budgets.upsert(UUID.randomUUID(), userId, month.atDay(1), amountCents, Instant.now())
        return budgets.findByUserIdAndMonth(userId, month)!!
    }

    @Transactional
    fun repeatPrevious(userId: UUID, month: YearMonth): Budget {
        val source = budgets.findLatestBefore(userId, month) ?: throw ApiException(ErrorCode.NO_PREVIOUS_BUDGET)
        return set(userId, month, source.amountCents)
    }

    @Transactional
    fun remove(userId: UUID, month: YearMonth) {
        budgets.delete(budgets.findByUserIdAndMonth(userId, month) ?: throw ApiException(ErrorCode.NOT_FOUND))
    }
}

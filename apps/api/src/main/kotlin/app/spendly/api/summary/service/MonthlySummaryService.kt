package app.spendly.api.summary.service

import app.spendly.api.budget.repository.BudgetRepository
import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.category.domain.Category
import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.domain.ExpenseScope
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.user.repository.UserRepository
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.domain.PageRequest
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val UPCOMING_LIMIT = 10
private const val FULL_SHARE_BASIS_POINTS = 10_000L

data class MonthlySummary(
    val month: YearMonth,
    val totalCents: Long,
    val paidCents: Long,
    val byCategory: List<CategoryShare>,
    val byBudgetGroup: List<BudgetGroupShare>,
    val upcoming: List<UpcomingInstallment>,
    val incomeCents: Long?,
    val budget: BudgetStatus?,
)

data class BudgetStatus(val amountCents: Long, val balanceCents: Long, val usedBasisPoints: Long)

data class CategoryShare(val category: Category, val totalCents: Long, val shareBasisPoints: Int)

data class BudgetGroupShare(val group: BudgetGroup, val totalCents: Long, val shareBasisPoints: Int)

data class UpcomingInstallment(val expense: Expense, val category: Category, val installment: ExpenseInstallment)

@Service
class MonthlySummaryService(
    private val installments: ExpenseInstallmentRepository,
    private val expenses: ExpenseRepository,
    private val categories: CategoryRepository,
    private val incomes: IncomeRepository,
    private val budgets: BudgetRepository,
    private val users: UserRepository,
) {

    @Transactional(readOnly = true)
    fun summarize(userId: UUID, month: YearMonth, scope: ExpenseScope?): MonthlySummary {
        val scopes = scope?.let(::listOf) ?: ExpenseScope.entries
        val due = installments.findDueBetween(userId, month.atDay(1), month.atEndOfMonth(), scopes)
        val upcoming = installments.findUpcomingPending(
            userId,
            month.atEndOfMonth(),
            scopes,
            PageRequest.of(0, UPCOMING_LIMIT),
        )
        val expensesById = expenses.findAllById((due + upcoming).map { it.expenseId }.toSet()).associateBy { it.id }
        val categoriesById = categories.findAllById(expensesById.values.map { it.categoryId }.toSet())
            .associateBy { it.id }
        fun categoryOf(installment: ExpenseInstallment) =
            categoriesById.getValue(expensesById.getValue(installment.expenseId).categoryId)

        val total = due.sumOf { it.amountCents }
        val categoryTotals = due.groupBy(::categoryOf)
            .map { (category, items) -> category to items.sumOf { it.amountCents } }
            .sortedWith(compareByDescending<Pair<Category, Long>> { it.second }.thenBy { it.first.name.lowercase() })
        val byCategory = categoryTotals.zip(basisPoints(categoryTotals.map { it.second })) { (category, sum), share ->
            CategoryShare(category, sum, share)
        }
        val groupTotals = BudgetGroup.entries.map { group ->
            categoryTotals.filter { it.first.budgetGroup == group }.sumOf { it.second }
        }
        val byGroup = BudgetGroup.entries.zip(groupTotals).zip(basisPoints(groupTotals)) { (group, sum), share ->
            BudgetGroupShare(group, sum, share)
        }
        return MonthlySummary(
            month = month,
            totalCents = total,
            paidCents = due.filter { it.isPaid }.sumOf { it.amountCents },
            byCategory = byCategory,
            byBudgetGroup = byGroup,
            upcoming = upcoming.map { UpcomingInstallment(expensesById.getValue(it.expenseId), categoryOf(it), it) },
            incomeCents = incomeCents(userId, month),
            budget = budgetStatus(userId, month),
        )
    }

    private fun budgetStatus(userId: UUID, month: YearMonth): BudgetStatus? =
        budgets.findByUserIdAndMonth(userId, month)?.let {
            val spentCents = installments.findDueBetween(userId, month.atDay(1), month.atEndOfMonth(), ExpenseScope.entries)
                .sumOf { installment -> installment.amountCents }
            BudgetStatus(
                amountCents = it.amountCents,
                balanceCents = it.amountCents - spentCents,
                usedBasisPoints = spentCents * FULL_SHARE_BASIS_POINTS / it.amountCents,
            )
        }

    private fun incomeCents(userId: UUID, month: YearMonth): Long? {
        val enabled = users.findByIdOrNull(userId)?.incomeTrackingEnabled == true
        return if (enabled) incomes.totalOfMonth(userId, month) else null
    }

    // Maior resto: arredonda para baixo e distribui os pontos que faltam pelos maiores restos, para somar 100%.
    private fun basisPoints(parts: List<Long>): List<Int> {
        val total = parts.sum()
        if (total == 0L) return parts.map { 0 }
        val floors = parts.map { it * FULL_SHARE_BASIS_POINTS / total }
        val missing = (FULL_SHARE_BASIS_POINTS - floors.sum()).toInt()
        val bumped = parts.indices
            .sortedByDescending { (parts[it] * FULL_SHARE_BASIS_POINTS) % total }
            .take(missing)
            .toSet()
        return floors.mapIndexed { index, floor -> floor.toInt() + if (index in bumped) 1 else 0 }
    }
}

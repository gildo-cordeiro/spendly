package app.spendly.api.balance.service

import app.spendly.api.balance.domain.AccountBalance
import app.spendly.api.balance.repository.AccountBalanceRepository
import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.goal.repository.GoalContributionRepository
import app.spendly.api.income.domain.Income
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.planning.domain.PlanDetails
import app.spendly.api.planning.repository.MonthlyPlanRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.LocalDate
import java.time.YearMonth
import org.springframework.stereotype.Service

/** Dias do mês em que o salário cai; dia 30 vira o último dia em fevereiro. */
private val SALARY_DAYS = listOf(15, 30)
private const val EARLY_RECEIPT_DAYS = 3L
private const val MAX_PAYDAYS_AHEAD = 12

data class Payable(val expense: Expense, val dueDate: LocalDate, val amountCents: Long)

data class Spendable(
    val spendableCents: Long,
    val accountBalanceCents: Long,
    val until: LocalDate,
    val payableCents: Long,
    val payables: List<Payable>,
    val savingsMissingCents: Long,
    val pendingReceipts: List<Income>,
)

data class SpendableResult(val spendable: Spendable?, val setupPending: Boolean)

@Service
class SpendableService(
    private val balances: AccountBalanceRepository,
    private val incomes: IncomeRepository,
    private val installments: ExpenseInstallmentRepository,
    private val expenses: ExpenseRepository,
    private val goalContributions: GoalContributionRepository,
    private val plans: MonthlyPlanRepository,
) {

    fun compute(owner: Ownership, today: LocalDate, savingsExpensesCents: Long): SpendableResult {
        if (owner.personal) return SpendableResult(null, setupPending = false)
        val anchor = balances.findOf(owner) ?: return SpendableResult(null, setupPending = true)
        val nextPayday = nextPendingPayday(owner, today)
        val until = nextPayday.minusDays(1)
        val payables = payablesUntil(owner, until)
        val payableCents = payables.sumOf { it.amountCents }
        val accountCents = accountBalance(owner, anchor, today)
        val missing = savingsMissing(owner, today, savingsExpensesCents)
        return SpendableResult(
            Spendable(
                spendableCents = accountCents - payableCents - missing,
                accountBalanceCents = accountCents,
                until = until,
                payableCents = payableCents,
                payables = payables,
                savingsMissingCents = missing,
                pendingReceipts = incomes.findNotYetReceived(owner, today, today.plusDays(EARLY_RECEIPT_DAYS)),
            ),
            setupPending = false,
        )
    }

    // Receita e meta contam por data; pagamento conta pelo instante em que foi marcado, porque é aí que o dinheiro sai.
    private fun accountBalance(owner: Ownership, anchor: AccountBalance, today: LocalDate): Long =
        anchor.balanceCents +
            incomes.totalReceivedBetween(owner, anchor.anchorDate, today) -
            installments.totalPaidSince(owner, anchor.setAt) -
            goalContributions.netTransfersBetween(owner, anchor.anchorDate.plusDays(1), today)

    private fun payablesUntil(owner: Ownership, until: LocalDate): List<Payable> {
        val pending = installments.findPendingDueUntil(owner, until)
        val expensesById = expenses.findAllById(pending.map { it.expenseId }.toSet()).associateBy { it.id }
        return pending.map { Payable(expensesById.getValue(it.expenseId), it.dueDate, it.amountCents) }
    }

    private fun nextPendingPayday(owner: Ownership, today: LocalDate): LocalDate {
        var payday = paydayAfter(today)
        repeat(MAX_PAYDAYS_AHEAD) {
            if (!incomes.existsReceivedEarly(owner, payday, today)) return payday
            payday = paydayAfter(payday)
        }
        return payday
    }

    private fun savingsMissing(owner: Ownership, today: LocalDate, savingsExpensesCents: Long): Long {
        val month = YearMonth.from(today)
        val details = plans.findForMonth(owner, month)?.details ?: PlanDetails.DEFAULT
        val planned = details.plannedCents(incomes.totalOfMonth(owner, month)).getValue(BudgetGroup.SAVINGS)
        val transferred = goalContributions.netSavedBetween(owner, month.atDay(1), month.atEndOfMonth()).coerceAtLeast(0)
        val saved = savingsExpensesCents + transferred
        return (planned - saved).coerceAtLeast(0)
    }

    private fun paydayAfter(date: LocalDate): LocalDate =
        listOf(YearMonth.from(date), YearMonth.from(date).plusMonths(1))
            .flatMap { month -> SALARY_DAYS.map { month.atDay(minOf(it, month.lengthOfMonth())) } }
            .first { it.isAfter(date) }
}

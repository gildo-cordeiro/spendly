package app.spendly.api.history.service

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.goal.repository.GoalContributionRepository
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.summary.service.BasisPoints
import app.spendly.api.summary.service.CategoryShare
import app.spendly.api.summary.service.MonthlySummaryService
import java.time.YearMonth
import java.time.temporal.ChronoUnit
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

const val MAX_HISTORY_MONTHS = 24L

data class MonthPoint(
    val month: YearMonth,
    val expensesCents: Long,
    val paidCents: Long,
    val incomeCents: Long?,
    val goalTransfersCents: Long,
    val balanceCents: Long?,
)

data class PaymentMethodShare(val paymentMethod: PaymentMethod, val totalCents: Long, val shareBasisPoints: Int)

data class MonthDistribution(
    val month: YearMonth,
    val totalCents: Long,
    val byPaymentMethod: List<PaymentMethodShare>,
    val byCategory: List<CategoryShare>,
)

@Service
class HistoryService(
    private val installments: ExpenseInstallmentRepository,
    private val expenses: ExpenseRepository,
    private val incomes: IncomeRepository,
    private val summaries: MonthlySummaryService,
    private val goalContributions: GoalContributionRepository,
) {

    @Transactional(readOnly = true)
    fun series(owner: Ownership, from: YearMonth, to: YearMonth): List<MonthPoint> {
        if (from.isAfter(to) || ChronoUnit.MONTHS.between(from, to) >= MAX_HISTORY_MONTHS) {
            throw ApiException(ErrorCode.INVALID_PERIOD)
        }
        val due = installments.findDueBetween(owner, from.atDay(1), to.atEndOfMonth()).groupBy { YearMonth.from(it.dueDate) }
        val incomeByMonth = incomes.findBetween(owner, from, to).groupBy { it.referenceMonth }
            .mapValues { (_, items) -> items.sumOf { it.amountCents } }
        return generateSequence(from) { it.plusMonths(1) }.takeWhile { !it.isAfter(to) }.map { month ->
            val items = due[month].orEmpty()
            val spent = items.sumOf { it.amountCents }
            val income = incomeByMonth[month] ?: 0
            val transfers = goalContributions.netTransfersBetween(owner, month.atDay(1), month.atEndOfMonth())
            MonthPoint(
                month = month,
                expensesCents = spent,
                paidCents = items.filter { it.isPaid }.sumOf { it.amountCents },
                incomeCents = income,
                goalTransfersCents = transfers,
                balanceCents = income - spent - transfers,
            )
        }.toList()
    }

    @Transactional(readOnly = true)
    fun distribution(owner: Ownership, month: YearMonth): MonthDistribution {
        val summary = summaries.summarize(owner, month)
        val due = installments.findDueBetween(owner, month.atDay(1), month.atEndOfMonth())
        val methodOf = expenses.findAllById(due.map { it.expenseId }.toSet()).associate { it.id to it.paymentMethod }
        val totals = PaymentMethod.entries.map { method ->
            due.filter { methodOf.getValue(it.expenseId) == method }.sumOf { it.amountCents }
        }
        return MonthDistribution(
            month = month,
            totalCents = summary.totalCents,
            byPaymentMethod = PaymentMethod.entries.zip(totals).zip(BasisPoints.distribute(totals)) { (method, sum), share ->
                PaymentMethodShare(method, sum, share)
            },
            byCategory = summary.byCategory,
        )
    }
}

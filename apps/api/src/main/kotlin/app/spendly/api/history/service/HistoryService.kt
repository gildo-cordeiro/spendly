package app.spendly.api.history.service

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.ExpenseScope
import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.summary.service.BasisPoints
import app.spendly.api.summary.service.CategoryShare
import app.spendly.api.summary.service.MonthlySummaryService
import app.spendly.api.user.repository.UserRepository
import java.time.YearMonth
import java.time.temporal.ChronoUnit
import java.util.UUID
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

const val MAX_HISTORY_MONTHS = 24L

data class MonthPoint(
    val month: YearMonth,
    val expensesCents: Long,
    val paidCents: Long,
    val incomeCents: Long?,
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
    private val users: UserRepository,
    private val summaries: MonthlySummaryService,
) {

    @Transactional(readOnly = true)
    fun series(userId: UUID, from: YearMonth, to: YearMonth): List<MonthPoint> {
        if (from.isAfter(to) || ChronoUnit.MONTHS.between(from, to) >= MAX_HISTORY_MONTHS) {
            throw ApiException(ErrorCode.INVALID_PERIOD)
        }
        val due = installments.findDueBetween(userId, from.atDay(1), to.atEndOfMonth()).groupBy { YearMonth.from(it.dueDate) }
        val trackIncome = users.findByIdOrNull(userId)?.incomeTrackingEnabled == true
        val incomeByMonth = if (trackIncome) {
            incomes.findBetween(userId, from, to).groupBy { it.referenceMonth }
                .mapValues { (_, items) -> items.sumOf { it.amountCents } }
        } else {
            emptyMap()
        }
        return generateSequence(from) { it.plusMonths(1) }.takeWhile { !it.isAfter(to) }.map { month ->
            val items = due[month].orEmpty()
            val spent = items.sumOf { it.amountCents }
            val income = if (trackIncome) incomeByMonth[month] ?: 0 else null
            MonthPoint(
                month = month,
                expensesCents = spent,
                paidCents = items.filter { it.isPaid }.sumOf { it.amountCents },
                incomeCents = income,
                balanceCents = income?.minus(spent),
            )
        }.toList()
    }

    @Transactional(readOnly = true)
    fun distribution(userId: UUID, month: YearMonth, scope: ExpenseScope?): MonthDistribution {
        val summary = summaries.summarize(userId, month, scope)
        val scopes = scope?.let(::listOf) ?: ExpenseScope.entries
        val due = installments.findDueBetween(userId, month.atDay(1), month.atEndOfMonth(), scopes)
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

package app.spendly.api.summary.service

import app.spendly.api.balance.service.SalaryDaysService
import app.spendly.api.balance.service.Spendable
import app.spendly.api.balance.service.SpendableService
import app.spendly.api.config.UserTimeZone
import app.spendly.api.planning.domain.PlanDetails
import app.spendly.api.planning.repository.MonthlyPlanRepository
import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.category.domain.Category
import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.recurring.domain.RecurringExpense
import app.spendly.api.recurring.repository.RecurringExpenseRepository
import app.spendly.api.goal.repository.GoalContributionRepository
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.user.repository.UserRepository
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import kotlin.math.abs
import org.springframework.data.domain.PageRequest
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
    val byRegistrant: List<RegistrantShare>,
    val incomeCents: Long,
    val transfersCents: Long,
    val availableBalanceCents: Long,
    val budget: BudgetStatus?,
    val nextMonthInstallments: NextMonthInstallments,
    val nextMonthRecurring: NextMonthRecurring,
    val forecast: MonthEndForecast,
    val spendable: Spendable?,
    val spendableSetupPending: Boolean,
) {
    val committedCents: Long get() = nextMonthInstallments.totalCents + nextMonthRecurring.totalCents
}

data class ForecastItem(val expense: Expense, val category: Category, val installment: ExpenseInstallment, val fixed: Boolean)

data class MonthEndForecast(
    val incomeCents: Long,
    val transfersCents: Long,
    val spentCents: Long,
    val upcomingInstallmentsCents: Long,
    val upcomingFixedCents: Long,
    val upcoming: List<ForecastItem>,
    val periods: List<ForecastPeriod>,
    val overdueCents: Long,
) {
    val balanceCents: Long get() = incomeCents - transfersCents - spentCents - upcomingInstallmentsCents - upcomingFixedCents

    val upcomingTotalCents: Long get() = upcoming.sumOf { it.installment.amountCents }

    val dailyTotals: List<ForecastDayTotal>
        get() = upcoming.groupBy { it.installment.dueDate }
            .map { (date, items) -> ForecastDayTotal(date, items.sumOf { it.installment.amountCents }) }
            .sortedBy { it.date }

    // Participação de cada parte no total considerado: a receita, ou a soma das partes se o mês fechar no negativo.
    // Retirada líquida de meta (transferência negativa) é dinheiro a mais no mês: não ocupa fatia, e o total
    // considerado passa a ser a receita mais a retirada.
    val shares: ForecastShares
        get() {
            val (spent, installments, fixed, transfers, balance) = BasisPoints.distribute(
                listOf(spentCents, upcomingInstallmentsCents, upcomingFixedCents, transfersCents.coerceAtLeast(0), abs(balanceCents)),
            )
            return ForecastShares(spent, installments, fixed, transfers, balance)
        }
}

enum class ForecastPeriodKind { BEFORE_SALARY, SALARY_DAY, AFTER_SALARY, REST_OF_MONTH }

data class ForecastPeriod(val kind: ForecastPeriodKind, val start: LocalDate, val end: LocalDate, val totalCents: Long)

data class ForecastDayTotal(val date: LocalDate, val totalCents: Long)

data class ForecastShares(
    val spentBasisPoints: Int,
    val upcomingInstallmentsBasisPoints: Int,
    val upcomingFixedBasisPoints: Int,
    val transfersBasisPoints: Int,
    val balanceBasisPoints: Int,
)

data class NextMonthRecurring(val totalCents: Long, val items: List<RecurringCommitment>)

data class RecurringCommitment(val expense: RecurringExpense, val category: Category, val dueDate: LocalDate)

data class NextMonthInstallments(val totalCents: Long, val purchases: List<InstallmentPurchase>)

data class InstallmentPurchase(
    val expense: Expense,
    val category: Category,
    val installment: ExpenseInstallment,
    val paidCount: Int,
)

data class BudgetStatus(val amountCents: Long, val balanceCents: Long, val usedBasisPoints: Long)

data class CategoryShare(val category: Category, val totalCents: Long, val shareBasisPoints: Int)

data class BudgetGroupShare(val group: BudgetGroup, val totalCents: Long, val shareBasisPoints: Int)

data class RegistrantShare(val userId: UUID, val name: String, val totalCents: Long, val shareBasisPoints: Int)

data class UpcomingInstallment(val expense: Expense, val category: Category, val installment: ExpenseInstallment)

@Service
class MonthlySummaryService(
    private val installments: ExpenseInstallmentRepository,
    private val expenses: ExpenseRepository,
    private val categories: CategoryRepository,
    private val incomes: IncomeRepository,
    private val plans: MonthlyPlanRepository,
    private val recurring: RecurringExpenseRepository,
    private val users: UserRepository,
    private val goalContributions: GoalContributionRepository,
    private val spendableService: SpendableService,
    private val salaryDays: SalaryDaysService,
) {

    @Transactional(readOnly = true)
    fun summarize(
        owner: Ownership,
        month: YearMonth,
        today: LocalDate = LocalDate.now(UserTimeZone.zone),
        withSpendable: Boolean = true,
    ): MonthlySummary {
        val due = installments.findDueBetween(owner, month.atDay(1), month.atEndOfMonth())
        val upcoming = installments.findUpcomingPending(
            owner,
            month.atEndOfMonth(),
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
        val byCategory = categoryTotals.zip(BasisPoints.distribute(categoryTotals.map { it.second })) { (category, sum), share ->
            CategoryShare(category, sum, share)
        }
        val groupTotals = BudgetGroup.entries.map { group ->
            categoryTotals.filter { it.first.budgetGroup == group }.sumOf { it.second }
        }
        val byGroup = BudgetGroup.entries.zip(groupTotals).zip(BasisPoints.distribute(groupTotals)) { (group, sum), share ->
            BudgetGroupShare(group, sum, share)
        }
        val byRegistrant = registrantShares(due, expensesById)
        val income = incomeCents(owner, month)
        val transfers = goalContributions.netTransfersBetween(owner, month.atDay(1), month.atEndOfMonth())
        val spendable = if (withSpendable && month == YearMonth.from(today)) {
            spendableService.compute(owner, today, byGroup.first { it.group == BudgetGroup.SAVINGS }.totalCents)
        } else {
            null
        }
        return MonthlySummary(
            month = month,
            totalCents = total,
            paidCents = due.filter { it.isPaid }.sumOf { it.amountCents },
            byCategory = byCategory,
            byBudgetGroup = byGroup,
            upcoming = upcoming.map { UpcomingInstallment(expensesById.getValue(it.expenseId), categoryOf(it), it) },
            byRegistrant = byRegistrant,
            incomeCents = income,
            transfersCents = transfers,
            availableBalanceCents = income - total - transfers,
            budget = spendingCeiling(owner, month, income, byGroup),
            nextMonthInstallments = nextMonthInstallments(owner, month.plusMonths(1)),
            nextMonthRecurring = nextMonthRecurring(owner, month.plusMonths(1)),
            forecast = forecast(owner, month, income, transfers, due, expensesById, categoriesById, today),
            spendable = spendable?.spendable,
            spendableSetupPending = spendable?.setupPending ?: false,
        )
    }

    private fun forecast(
        owner: Ownership,
        month: YearMonth,
        incomeCents: Long,
        transfersCents: Long,
        due: List<ExpenseInstallment>,
        expensesById: Map<UUID, Expense>,
        categoriesById: Map<UUID, Category>,
        today: LocalDate,
    ): MonthEndForecast {
        val (upcoming, spent) = due.partition { !it.isPaid && it.dueDate.isAfter(today) }
        val items = upcoming
            .map {
                val expense = expensesById.getValue(it.expenseId)
                ForecastItem(expense, categoriesById.getValue(expense.categoryId), it, expense.recurringExpenseId != null)
            }
            .sortedWith(compareBy({ it.installment.dueDate }, { it.expense.description.lowercase() }))
        return MonthEndForecast(
            incomeCents = incomeCents,
            transfersCents = transfersCents,
            spentCents = spent.sumOf { it.amountCents },
            upcomingInstallmentsCents = items.filter { !it.fixed }.sumOf { it.installment.amountCents },
            upcomingFixedCents = items.filter { it.fixed }.sumOf { it.installment.amountCents },
            upcoming = items,
            periods = forecastPeriods(items, month, salaryDays.days(owner), today),
            overdueCents = if (month == YearMonth.from(today)) {
                due.filter { !it.isPaid && it.dueDate.isBefore(today) }.sumOf { it.amountCents }
            } else {
                0
            },
        )
    }

    // O corte segue o primeiro dia de salário do mês; depois dele (ou no próprio dia), sobra um período só.
    private fun forecastPeriods(items: List<ForecastItem>, month: YearMonth, days: List<Int>, today: LocalDate): List<ForecastPeriod> {
        val start = maxOf(month.atDay(1), today.plusDays(1))
        val end = month.atEndOfMonth()
        val payday = month.atDay(minOf(days.min(), month.lengthOfMonth()))
        val ranges = if (payday.isAfter(today)) {
            listOf(
                Triple(ForecastPeriodKind.BEFORE_SALARY, start, payday.minusDays(1)),
                Triple(ForecastPeriodKind.SALARY_DAY, payday, payday),
                Triple(ForecastPeriodKind.AFTER_SALARY, payday.plusDays(1), end),
            )
        } else {
            listOf(Triple(ForecastPeriodKind.REST_OF_MONTH, start, end))
        }
        return ranges.mapNotNull { (kind, from, to) ->
            val inside = items.filter { it.installment.dueDate in from..to }
            if (inside.isEmpty()) null else ForecastPeriod(kind, from, to, inside.sumOf { it.installment.amountCents })
        }
    }

    private fun nextMonthRecurring(owner: Ownership, nextMonth: YearMonth): NextMonthRecurring {
        val active = recurring.findOfOwner(owner, includeInactive = false)
            .filter { it.startsBy(nextMonth) && it.coversMonth(nextMonth) }
        val categoriesById = categories.findAllById(active.map { it.categoryId }.toSet()).associateBy { it.id }
        return NextMonthRecurring(
            totalCents = active.sumOf { it.amountCents },
            items = active.map { RecurringCommitment(it, categoriesById.getValue(it.categoryId), it.dueDateIn(nextMonth)) },
        )
    }

    private fun nextMonthInstallments(owner: Ownership, nextMonth: YearMonth): NextMonthInstallments {
        val pending = installments.findDueBetween(owner, nextMonth.atDay(1), nextMonth.atEndOfMonth())
            .filter { !it.isPaid }
        val expensesById = expenses.findAllById(pending.map { it.expenseId }.toSet())
            .filter { it.installmentCount > 1 }
            .associateBy { it.id }
        val purchases = pending.filter { it.expenseId in expensesById }
        val categoriesById = categories.findAllById(expensesById.values.map { it.categoryId }.toSet())
            .associateBy { it.id }
        val paidCounts = installments.findByExpenseIdInOrderByNumber(expensesById.keys)
            .filter { it.isPaid }
            .groupingBy { it.expenseId }
            .eachCount()
        return NextMonthInstallments(
            totalCents = purchases.sumOf { it.amountCents },
            purchases = purchases
                .map {
                    val expense = expensesById.getValue(it.expenseId)
                    val paidBeforeFirst = expense.firstInstallmentNumber - 1
                    val paidCount = (paidCounts[it.expenseId] ?: 0) + paidBeforeFirst
                    InstallmentPurchase(expense, categoriesById.getValue(expense.categoryId), it, paidCount)
                }
                .sortedWith(compareBy({ it.installment.dueDate }, { it.expense.description.lowercase() })),
        )
    }

    private fun registrantShares(due: List<ExpenseInstallment>, expensesById: Map<UUID, Expense>): List<RegistrantShare> {
        val totals = due.groupBy { expensesById.getValue(it.expenseId).registeredBy }
            .mapValues { (_, items) -> items.sumOf { it.amountCents } }
        val namesById = users.findAllById(totals.keys).associate { it.id to it.name }
        val ordered = totals.entries
            .map { (userId, total) -> Triple(userId, namesById.getValue(userId), total) }
            .sortedWith(compareByDescending<Triple<UUID, String, Long>> { it.third }.thenBy { it.second.lowercase() })
        return ordered.zip(BasisPoints.distribute(ordered.map { it.third })) { (userId, name, total), share ->
            RegistrantShare(userId, name, total, share)
        }
    }

    private fun spendingCeiling(
        owner: Ownership,
        month: YearMonth,
        incomeCents: Long,
        byGroup: List<BudgetGroupShare>,
    ): BudgetStatus? {
        if (incomeCents <= 0) return null
        val ceilingCents = (plans.findForMonth(owner, month)?.details ?: PlanDetails.DEFAULT).spendingCeilingCents(incomeCents)
        if (ceilingCents <= 0) return null
        val spentCents = byGroup.filter { it.group != BudgetGroup.SAVINGS }.sumOf { it.totalCents }
        return BudgetStatus(
            amountCents = ceilingCents,
            balanceCents = ceilingCents - spentCents,
            usedBasisPoints = spentCents * FULL_SHARE_BASIS_POINTS / ceilingCents,
        )
    }

    private fun incomeCents(owner: Ownership, month: YearMonth): Long = incomes.totalOfMonth(owner, month)
}

package app.spendly.api.installment.service

import app.spendly.api.card.domain.Card
import app.spendly.api.card.repository.CardRepository
import app.spendly.api.category.domain.Category
import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.config.UserTimeZone
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

const val MAX_SCHEDULE_MONTHS = 60

data class InstallmentSchedule(
    val from: YearMonth,
    val cards: List<Card>,
    val months: List<ScheduleMonth>,
    val purchases: List<SchedulePurchase>,
)

data class ScheduleCardTotal(
    val cardId: UUID?,
    val totalCents: Long,
    val pendingCents: Long,
    val endingCents: Long,
    val endingCount: Int,
)

data class ScheduleMonth(
    val month: YearMonth,
    val totalCents: Long,
    val pendingCents: Long,
    val endingCents: Long,
    val endingCount: Int,
    val byCard: List<ScheduleCardTotal>,
    val items: List<ScheduleItem>,
)

data class ScheduleItem(
    val expense: Expense,
    val category: Category,
    val installment: ExpenseInstallment,
    val last: Boolean,
)

data class SchedulePurchase(
    val expense: Expense,
    val category: Category,
    val nextInstallment: ExpenseInstallment,
    val paidCount: Int,
    val remainingCents: Long,
    val lastDueDate: LocalDate,
)

@Service
class InstallmentScheduleService(
    private val installments: ExpenseInstallmentRepository,
    private val expenses: ExpenseRepository,
    private val categories: CategoryRepository,
    private val cards: CardRepository,
) {

    @Transactional(readOnly = true)
    fun schedule(
        owner: Ownership,
        reference: YearMonth? = null,
        months: Int? = null,
    ): InstallmentSchedule {
        if (months != null && months !in 1..MAX_SCHEDULE_MONTHS) throw ApiException(ErrorCode.INVALID_SCHEDULE_MONTHS)
        val from = reference ?: YearMonth.now(UserTimeZone.zone)

        val all = installments.findOfUnsettledPurchases(owner, from.atDay(1), from.atEndOfMonth())
        val expensesById = expenses.findAllById(all.map { it.expenseId }.toSet()).associateBy { it.id }
        val categoriesById = categories.findAllById(expensesById.values.map { it.categoryId }.toSet()).associateBy { it.id }
        val cardsById = cards.findAllById(expensesById.values.mapNotNull { it.cardId }.toSet()).associateBy { it.id }
        val byPurchase = all.groupBy { it.expenseId }

        val lastMonth = months?.let { from.plusMonths(it - 1L) }
            ?: minOf(all.maxOfOrNull { YearMonth.from(it.dueDate) } ?: from, from.plusMonths(MAX_SCHEDULE_MONTHS - 1L))
        val byMonth = all.filter { !YearMonth.from(it.dueDate).isBefore(from) && !YearMonth.from(it.dueDate).isAfter(lastMonth) }
            .groupBy { YearMonth.from(it.dueDate) }

        return InstallmentSchedule(
            from = from,
            cards = cardsById.values.sortedWith(compareBy({ it.name.lowercase() }, { it.id })),
            months = generateSequence(from) { it.plusMonths(1) }.takeWhile { !it.isAfter(lastMonth) }.map { month ->
                val items = byMonth[month].orEmpty().map {
                    val expense = expensesById.getValue(it.expenseId)
                    ScheduleItem(expense, categoriesById.getValue(expense.categoryId), it, last = it.number == expense.installmentCount)
                }.sortedWith(compareByDescending<ScheduleItem> { it.installment.amountCents }.thenBy { it.expense.description.lowercase() })
                ScheduleMonth(
                    month = month,
                    totalCents = items.sumOf { it.installment.amountCents },
                    pendingCents = items.filter { !it.installment.isPaid }.sumOf { it.installment.amountCents },
                    endingCents = items.filter { it.last }.sumOf { it.installment.amountCents },
                    endingCount = items.count { it.last },
                    byCard = items.groupBy { it.expense.cardId }.map { (cardId, group) ->
                        ScheduleCardTotal(
                            cardId = cardId,
                            totalCents = group.sumOf { it.installment.amountCents },
                            pendingCents = group.filter { !it.installment.isPaid }.sumOf { it.installment.amountCents },
                            endingCents = group.filter { it.last }.sumOf { it.installment.amountCents },
                            endingCount = group.count { it.last },
                        )
                    }.sortedWith(compareBy({ it.cardId == null }, { it.cardId?.let { id -> cardsById[id]?.name?.lowercase() } }, { it.cardId })),
                    items = items,
                )
            }.toList(),
            purchases = byPurchase.mapNotNull { (expenseId, parts) ->
                purchase(expensesById.getValue(expenseId), categoriesById, parts, from.atDay(1))
            }
                .sortedWith(compareBy({ it.lastDueDate }, { it.expense.description.lowercase() })),
        )
    }

    private fun purchase(
        expense: Expense,
        categoriesById: Map<UUID, Category>,
        parts: List<ExpenseInstallment>,
        start: LocalDate,
    ): SchedulePurchase? {
        val pending = parts.filter { !it.isPaid && !it.dueDate.isBefore(start) }
        if (pending.isEmpty()) return null
        return SchedulePurchase(
            expense = expense,
            category = categoriesById.getValue(expense.categoryId),
            nextInstallment = pending.minBy { it.number },
            paidCount = parts.count { it.isPaid } + expense.firstInstallmentNumber - 1,
            remainingCents = pending.sumOf { it.amountCents },
            lastDueDate = parts.maxOf { it.dueDate },
        )
    }
}

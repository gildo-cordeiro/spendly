package app.spendly.api.expense.web

import app.spendly.api.card.repository.CardRepository
import app.spendly.api.card.web.CardResponse
import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.category.web.CategoryResponse
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.service.MonthlyExpense
import app.spendly.api.recurring.repository.RecurringExpenseRepository
import app.spendly.api.user.repository.UserRepository
import java.time.YearMonth
import org.springframework.stereotype.Component

@Component
internal class ExpenseResponses(
    private val categories: CategoryRepository,
    private val cards: CardRepository,
    private val users: UserRepository,
    private val installments: ExpenseInstallmentRepository,
    private val recurring: RecurringExpenseRepository,
) {

    fun of(expense: Expense): ExpenseResponse = of(listOf(expense)).single()

    fun ofMonth(items: List<MonthlyExpense>): List<MonthlyExpenseResponse> =
        of(items.map { it.expense }).zip(items) { expense, item ->
            MonthlyExpenseResponse(expense, InstallmentResponse.from(item.installment))
        }

    fun of(expenses: List<Expense>): List<ExpenseResponse> {
        if (expenses.isEmpty()) return emptyList()
        val categoriesById = categories.findAllById(expenses.map { it.categoryId }.toSet()).associateBy { it.id }
        val cardsById = cards.findAllById(expenses.mapNotNull { it.cardId }.toSet()).associateBy { it.id }
        val usersById = users.findAllById(expenses.flatMap { listOf(it.registeredBy, it.paidBy) }.toSet()).associateBy { it.id }
        val installmentsByExpense = installments.findByExpenseIdInOrderByNumber(expenses.map { it.id }.toSet())
            .groupBy { it.expenseId }
        val endMonthsByRecurring = recurring.findAllById(expenses.mapNotNull { it.recurringExpenseId }.toSet())
            .associate { it.id to it.endMonth?.let(YearMonth::from) }
        return expenses.map { expense ->
            val author = usersById.getValue(expense.registeredBy)
            ExpenseResponse(
                id = expense.id,
                description = expense.description,
                note = expense.note,
                amountCents = expense.amountCents,
                category = CategoryResponse.from(categoriesById.getValue(expense.categoryId)),
                paymentMethod = expense.paymentMethod,
                card = expense.cardId?.let { CardResponse.from(cardsById.getValue(it)) },
                date = expense.date,
                installmentCount = expense.installmentCount,
                firstInstallmentNumber = expense.firstInstallmentNumber,
                recurring = expense.recurringExpenseId != null,
                recurringUntil = expense.recurringExpenseId?.let(endMonthsByRecurring::get),
                registeredBy = ExpenseAuthorResponse(author.id, author.name),
                paidBy = usersById.getValue(expense.paidBy).let { ExpenseAuthorResponse(it.id, it.name) },
                createdAt = expense.createdAt,
                installments = installmentsByExpense[expense.id].orEmpty().map(InstallmentResponse::from),
            )
        }
    }
}

package app.spendly.api.expense

import app.spendly.api.category.CategoryRepository
import app.spendly.api.category.CategoryResponse
import app.spendly.api.user.UserRepository
import org.springframework.stereotype.Component

@Component
internal class ExpenseResponses(
    private val categories: CategoryRepository,
    private val users: UserRepository,
) {

    fun of(expense: Expense): ExpenseResponse = of(listOf(expense)).single()

    fun of(expenses: List<Expense>): List<ExpenseResponse> {
        val categoriesById = categories.findAllById(expenses.map { it.categoryId }.toSet()).associateBy { it.id }
        val usersById = users.findAllById(expenses.map { it.registeredBy }.toSet()).associateBy { it.id }
        return expenses.map { expense ->
            val author = usersById.getValue(expense.registeredBy)
            ExpenseResponse(
                id = expense.id,
                description = expense.description,
                amountCents = expense.amountCents,
                category = CategoryResponse.from(categoriesById.getValue(expense.categoryId)),
                paymentMethod = expense.paymentMethod,
                date = expense.date,
                installmentCount = expense.installmentCount,
                scope = expense.scope,
                registeredBy = ExpenseAuthorResponse(author.id, author.name),
                createdAt = expense.createdAt,
            )
        }
    }
}

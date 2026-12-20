package app.spendly.api.recurring.web

import app.spendly.api.category.web.CategoryResponse
import app.spendly.api.recurring.domain.RecurringExpenseDetails
import app.spendly.api.recurring.service.RecurringView
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.Min
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Positive
import jakarta.validation.constraints.Size
import java.time.Instant
import java.util.UUID

private const val MAX_AMOUNT_CENTS = 100_000_000_000L

data class RecurringExpenseRequest(
    @field:NotBlank @field:Size(max = 120) val description: String?,
    @field:NotNull @field:Positive @field:Max(MAX_AMOUNT_CENTS)
    @field:Schema(description = "Valor mensal em centavos", example = "150000")
    val amountCents: Long?,
    @field:NotNull val categoryId: UUID?,
    @field:NotNull @field:Min(1) @field:Max(31)
    @field:Schema(description = "Dia do mês do vencimento; em meses mais curtos vale o último dia", example = "5")
    val dayOfMonth: Int?,
) {
    fun toDetails() = RecurringExpenseDetails(description!!.trim(), amountCents!!, categoryId!!, dayOfMonth!!)
}

@Schema(name = "RecurringExpense")
data class RecurringExpenseResponse(
    val id: UUID,
    val description: String,
    @field:Schema(description = "Valor mensal em centavos") val amountCents: Long,
    val category: CategoryResponse,
    val dayOfMonth: Int,
    val active: Boolean,
    val createdAt: Instant,
) {
    companion object {
        fun from(view: RecurringView) = RecurringExpenseResponse(
            view.expense.id,
            view.expense.description,
            view.expense.amountCents,
            CategoryResponse.from(view.category),
            view.expense.dayOfMonth,
            view.expense.active,
            view.expense.createdAt,
        )
    }
}

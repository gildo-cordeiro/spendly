package app.spendly.api.budget.web

import app.spendly.api.budget.domain.Budget
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Positive
import java.time.YearMonth

private const val MAX_AMOUNT_CENTS = 100_000_000_000L

data class BudgetRequest(
    @field:NotNull @field:Positive @field:Max(MAX_AMOUNT_CENTS)
    @field:Schema(description = "Orçamento do mês em centavos", example = "400000")
    val amountCents: Long?,
)

@Schema(name = "Budget")
data class BudgetResponse(
    val month: YearMonth,
    @field:Schema(description = "Orçamento do mês em centavos") val amountCents: Long,
) {
    companion object {
        fun from(budget: Budget) = BudgetResponse(budget.month, budget.amountCents)
    }
}

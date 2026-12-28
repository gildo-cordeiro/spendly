package app.spendly.api.balance.web

import app.spendly.api.balance.service.SalaryDaysState
import app.spendly.api.balance.service.SalarySuggestion
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.NotEmpty
import jakarta.validation.constraints.Size

@Schema(name = "SetSalaryDaysRequest")
data class SetSalaryDaysRequest(
    @field:Schema(description = "Dias do mês (1 a 31), de 1 a 4; dia maior que o mês vale o último dia")
    @field:NotEmpty
    @field:Size(max = 4)
    val days: List<Int>,
)

@Schema(name = "SalarySuggestion", description = "Receita fixa da categoria Salário que pode virar dia de salário")
data class SalarySuggestionResponse(
    val description: String,
    @field:Schema(description = "Valor em centavos") val amountCents: Long,
    val day: Int,
    @field:Schema(description = "Se o dia já está entre os dias de salário") val used: Boolean,
) {
    companion object {
        fun from(suggestion: SalarySuggestion) =
            SalarySuggestionResponse(suggestion.description, suggestion.amountCents, suggestion.day, suggestion.used)
    }
}

@Schema(name = "SalaryDays")
data class SalaryDaysResponse(
    val days: List<Int>,
    val suggestions: List<SalarySuggestionResponse>,
) {
    companion object {
        fun from(state: SalaryDaysState) =
            SalaryDaysResponse(state.days, state.suggestions.map(SalarySuggestionResponse::from))
    }
}

package app.spendly.api.planning.web

import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.planning.domain.PlanDetails
import app.spendly.api.planning.service.GroupIndicator
import app.spendly.api.planning.service.GroupStatus
import app.spendly.api.planning.service.PlanIndicators
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.Min
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Positive
import java.time.YearMonth

private const val MAX_INCOME_CENTS = 100_000_000_000L
private const val BASIS_POINTS_NOTE = "em pontos-base (10000 = 100%)"

data class PlanRequest(
    @field:NotNull @field:Positive @field:Max(MAX_INCOME_CENTS)
    @field:Schema(description = "Renda do mês em centavos", example = "500000")
    val incomeCents: Long?,
    @field:Min(0) @field:Max(10_000)
    @field:Schema(description = "Necessidades $BASIS_POINTS_NOTE; sem os três percentuais vale 50/30/20", example = "5000")
    val needsBasisPoints: Int?,
    @field:Min(0) @field:Max(10_000) @field:Schema(description = "Desejos $BASIS_POINTS_NOTE", example = "3000")
    val wantsBasisPoints: Int?,
    @field:Min(0) @field:Max(10_000) @field:Schema(description = "Poupança $BASIS_POINTS_NOTE", example = "2000")
    val savingsBasisPoints: Int?,
) {
    fun toDetails(): PlanDetails {
        val percentages = listOf(needsBasisPoints, wantsBasisPoints, savingsBasisPoints)
        return when {
            percentages.all { it == null } -> PlanDetails(
                incomeCents!!,
                PlanDetails.DEFAULT_NEEDS,
                PlanDetails.DEFAULT_WANTS,
                PlanDetails.DEFAULT_SAVINGS,
            )
            percentages.any { it == null } -> throw ApiException(ErrorCode.INVALID_PERCENTAGES)
            else -> PlanDetails(incomeCents!!, needsBasisPoints!!, wantsBasisPoints!!, savingsBasisPoints!!)
        }
    }
}

@Schema(name = "GroupIndicator")
data class GroupIndicatorResponse(
    val budgetGroup: BudgetGroup,
    @field:Schema(description = "Percentual do grupo $BASIS_POINTS_NOTE") val basisPoints: Int,
    @field:Schema(description = "Valor planejado em centavos; o resto da divisão fica nas necessidades")
    val plannedCents: Long,
    @field:Schema(description = "Gasto do grupo no mês em centavos, só parcelas que vencem no mês")
    val usedCents: Long,
    @field:Schema(description = "Planejado menos usado em centavos; negativo quando estourou")
    val remainingCents: Long,
    @field:Schema(description = "Parte do planejado usada $BASIS_POINTS_NOTE; 0 se o planejado é zero")
    val usedBasisPoints: Long,
    @field:Schema(description = "ON_TRACK até 80% usado, NEAR_LIMIT de 80% a 100%, EXCEEDED acima do planejado")
    val status: GroupStatus,
) {
    companion object {
        fun from(indicator: GroupIndicator) = GroupIndicatorResponse(
            indicator.group,
            indicator.basisPoints,
            indicator.plannedCents,
            indicator.usedCents,
            indicator.remainingCents,
            indicator.usedBasisPoints,
            indicator.status,
        )
    }
}

@Schema(name = "MonthlyPlan")
data class MonthlyPlanResponse(
    val month: YearMonth,
    @field:Schema(description = "Renda do mês em centavos") val incomeCents: Long,
    @field:Schema(description = "Necessidades, desejos e poupança, nesta ordem") val groups: List<GroupIndicatorResponse>,
    @field:Schema(description = "Gasto em categorias sem classificação, fora dos três grupos, em centavos")
    val unclassifiedCents: Long,
) {
    companion object {
        fun from(indicators: PlanIndicators) = MonthlyPlanResponse(
            indicators.month,
            indicators.plan.incomeCents,
            indicators.groups.map(GroupIndicatorResponse::from),
            indicators.unclassifiedCents,
        )
    }
}

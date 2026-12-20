package app.spendly.api.goal.web

import app.spendly.api.goal.domain.GoalDetails
import app.spendly.api.goal.service.ContributionView
import app.spendly.api.goal.service.GoalDetail
import app.spendly.api.goal.service.GoalProgress
import app.spendly.api.goal.service.GoalStatus
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Positive
import jakarta.validation.constraints.Size
import java.time.Instant
import java.time.LocalDate
import java.util.UUID

private const val MAX_AMOUNT_CENTS = 100_000_000_000L

data class GoalRequest(
    @field:NotBlank @field:Size(max = 80) val name: String?,
    @field:NotNull @field:Positive @field:Max(MAX_AMOUNT_CENTS)
    @field:Schema(description = "Valor da meta em centavos", example = "1000000")
    val targetCents: Long?,
    @field:Schema(description = "Prazo opcional", nullable = true) val deadline: LocalDate?,
) {
    fun toDetails() = GoalDetails(name!!.trim(), targetCents!!, deadline)
}

data class ContributionRequest(
    @field:NotNull @field:Positive @field:Max(MAX_AMOUNT_CENTS)
    @field:Schema(description = "Valor do aporte em centavos", example = "50000")
    val amountCents: Long?,
    @field:NotNull @field:Schema(description = "Data do aporte") val date: LocalDate?,
) {
    fun amount() = amountCents!!

    fun day() = date!!
}

@Schema(name = "GoalContribution")
data class ContributionResponse(
    val id: UUID,
    @field:Schema(description = "Valor do aporte em centavos") val amountCents: Long,
    val date: LocalDate,
    val registeredBy: UUID,
    val registeredByName: String,
    val createdAt: Instant,
) {
    companion object {
        fun from(view: ContributionView) = ContributionResponse(
            view.contribution.id,
            view.contribution.amountCents,
            view.contribution.date,
            view.contribution.registeredBy,
            view.registeredByName,
            view.contribution.createdAt,
        )
    }
}

@Schema(name = "Goal")
data class GoalResponse(
    val id: UUID,
    val name: String,
    @field:Schema(description = "Valor da meta em centavos") val targetCents: Long,
    @field:Schema(nullable = true) val deadline: LocalDate?,
    @field:Schema(description = "Soma dos aportes, em centavos") val savedCents: Long,
    @field:Schema(description = "Quanto falta para a meta, em centavos (0 quando atingida)") val remainingCents: Long,
    @field:Schema(description = "Progresso em pontos-base (10000 = 100%), limitado a 10000") val progressBasisPoints: Long,
    val status: GoalStatus,
    val archived: Boolean,
    val createdAt: Instant,
) {
    companion object {
        fun from(progress: GoalProgress) = GoalResponse(
            progress.goal.id,
            progress.goal.name,
            progress.goal.targetCents,
            progress.goal.deadline,
            progress.savedCents,
            progress.remainingCents,
            progress.progressBasisPoints,
            progress.status,
            progress.goal.archived,
            progress.goal.createdAt,
        )
    }
}

@Schema(name = "GoalDetail")
data class GoalDetailResponse(
    val goal: GoalResponse,
    @field:Schema(description = "Aportes, do mais recente para o mais antigo") val contributions: List<ContributionResponse>,
) {
    companion object {
        fun from(detail: GoalDetail) = GoalDetailResponse(
            GoalResponse.from(detail.progress),
            detail.contributions.map(ContributionResponse::from),
        )
    }
}

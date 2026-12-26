package app.spendly.api.goal.web

import app.spendly.api.goal.domain.ContributionKind
import app.spendly.api.goal.domain.GoalDetails
import app.spendly.api.goal.interest.YieldEstimate
import app.spendly.api.goal.service.ContributionView
import app.spendly.api.goal.service.GoalDetail
import app.spendly.api.goal.service.GoalProgress
import app.spendly.api.goal.service.GoalStatus
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.AssertTrue
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.Min
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Positive
import jakarta.validation.constraints.PositiveOrZero
import jakarta.validation.constraints.Size
import java.time.Instant
import java.time.LocalDate
import java.util.UUID

private const val MAX_AMOUNT_CENTS = 100_000_000_000L
private const val MAX_RESERVE_MONTHS = 36L
private const val DEFAULT_RESERVE_MONTHS = 6
private const val MAX_CDI_PERCENT = 200L

data class GoalRequest(
    @field:NotBlank @field:Size(max = 80) val name: String?,
    @field:Positive @field:Max(MAX_AMOUNT_CENTS)
    @field:Schema(description = "Valor da meta em centavos; na reserva de emergência é calculado pela API e só vale sem histórico de gastos", example = "1000000", nullable = true)
    val targetCents: Long?,
    @field:Schema(description = "Prazo opcional", nullable = true) val deadline: LocalDate?,
    @field:Schema(description = "Marca a meta como reserva de emergência (uma ativa por perfil)", nullable = true) val emergencyReserve: Boolean? = null,
    @field:Min(1) @field:Max(MAX_RESERVE_MONTHS)
    @field:Schema(description = "Meses de gastos essenciais que a reserva deve cobrir; padrão 6", nullable = true)
    val reserveTargetMonths: Int? = null,
    @field:Min(1) @field:Max(MAX_CDI_PERCENT)
    @field:Schema(description = "Quanto do CDI a caixinha da reserva rende, em %; padrão 100", nullable = true)
    val cdiPercent: Int? = null,
) {
    fun toDetails(): GoalDetails {
        val months = if (emergencyReserve == true) reserveTargetMonths ?: DEFAULT_RESERVE_MONTHS else reserveTargetMonths
        return GoalDetails(name!!.trim(), targetCents ?: 0L, deadline, months, cdiPercent)
    }

    @get:AssertTrue(message = "Informe o valor da meta")
    @get:Schema(hidden = true)
    val targetPresent: Boolean get() = targetCents != null || emergencyReserve == true || reserveTargetMonths != null
}

data class WithdrawalRequest(
    @field:NotNull @field:Positive @field:Max(MAX_AMOUNT_CENTS)
    @field:Schema(description = "Valor da retirada em centavos", example = "80000")
    val amountCents: Long?,
    @field:NotNull @field:Schema(description = "Data da retirada") val date: LocalDate?,
    @field:Size(max = 120) @field:Schema(description = "Motivo opcional", nullable = true) val note: String?,
)

data class YieldAdjustmentRequest(
    @field:NotNull @field:PositiveOrZero @field:Max(MAX_AMOUNT_CENTS)
    @field:Schema(description = "Saldo atual da caixinha no banco, em centavos", example = "608130")
    val balanceCents: Long?,
    @field:NotNull @field:Schema(description = "Data do ajuste") val date: LocalDate?,
)

data class ContributionKindRequest(
    @field:NotNull @field:Schema(description = "DEPOSIT ou YIELD; retirada não muda de tipo") val kind: ContributionKind?,
)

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
    @field:Schema(description = "Valor em centavos: positivo é guardado, negativo é retirada") val amountCents: Long,
    val date: LocalDate,
    @field:Schema(nullable = true) val note: String?,
    @field:Schema(description = "Depósito, retirada ou rendimento") val kind: ContributionKind,
    val registeredBy: UUID,
    val registeredByName: String,
    @field:Schema(description = "true quando o Spendly lançou o rendimento sozinho no fim do mês") val automatic: Boolean,
    val createdAt: Instant,
) {
    companion object {
        fun from(view: ContributionView) = ContributionResponse(
            view.contribution.id,
            view.contribution.amountCents,
            view.contribution.date,
            view.contribution.note,
            view.contribution.kind,
            view.contribution.registeredBy,
            view.registeredByName,
            view.contribution.automatic,
            view.contribution.createdAt,
        )
    }
}

@Schema(name = "YieldEstimate", description = "Estimativa do rendimento líquido da reserva desde o último ajuste; não entra no saldo do mês")
data class YieldEstimateResponse(
    @field:Schema(description = "Data do último ajuste ao saldo real (ou do primeiro depósito)") val sinceDate: LocalDate,
    @field:Schema(description = "Rendimento bruto estimado, em centavos") val grossCents: Long,
    @field:Schema(description = "IOF provisionado, em centavos") val iofCents: Long,
    @field:Schema(description = "IR provisionado, em centavos") val irCents: Long,
    @field:Schema(description = "Rendimento líquido estimado, em centavos") val netCents: Long,
    @field:Schema(description = "Percentual do CDI usado") val cdiPercent: Int,
    @field:Schema(description = "CDI anualizado em pontos-base (1365 = 13,65% ao ano), pela última taxa diária") val cdiAnnualBasisPoints: Long,
    @field:Schema(description = "Última data com taxa publicada pelo Banco Central") val ratesUpTo: LocalDate,
) {
    companion object {
        fun from(estimate: YieldEstimate) = YieldEstimateResponse(
            estimate.sinceDate, estimate.grossCents, estimate.iofCents, estimate.irCents, estimate.netCents,
            estimate.cdiPercent, estimate.cdiAnnualBasisPoints, estimate.ratesUpTo,
        )
    }
}

@Schema(name = "Goal")
data class GoalResponse(
    val id: UUID,
    val name: String,
    @field:Schema(description = "Valor da meta em centavos; na reserva de emergência é meses de alvo vezes os gastos essenciais mensais") val targetCents: Long,
    @field:Schema(nullable = true) val deadline: LocalDate?,
    @field:Schema(description = "Marca a reserva de emergência do perfil") val emergencyReserve: Boolean,
    @field:Schema(description = "Meses de gastos essenciais que a reserva deve cobrir", nullable = true) val reserveTargetMonths: Int?,
    @field:Schema(description = "Gastos essenciais mensais (média dos últimos 3 meses com gasto), em centavos; só na reserva", nullable = true) val monthlyEssentialCents: Long?,
    @field:Schema(description = "Meses de gastos essenciais cobertos pelo guardado, em centésimos (340 = 3,4 meses); só na reserva", nullable = true) val coverageMonthsHundredths: Long?,
    @field:Schema(description = "Soma dos aportes menos as retiradas, em centavos") val savedCents: Long,
    @field:Schema(description = "Quanto falta para a meta, em centavos (0 quando atingida)") val remainingCents: Long,
    @field:Schema(description = "Progresso em pontos-base (10000 = 100%), limitado a 10000") val progressBasisPoints: Long,
    val status: GoalStatus,
    val archived: Boolean,
    val createdAt: Instant,
    @field:Schema(description = "Quanto do CDI a caixinha rende, em %; só na reserva", nullable = true) val cdiPercent: Int?,
    @field:Schema(description = "Rendimento estimado; só na reserva e quando há taxas do CDI", nullable = true) val yieldEstimate: YieldEstimateResponse?,
) {
    companion object {
        fun from(progress: GoalProgress) = GoalResponse(
            progress.goal.id,
            progress.goal.name,
            progress.targetCents,
            progress.goal.deadline,
            progress.goal.emergencyReserve,
            progress.goal.reserveTargetMonths,
            progress.monthlyEssentialCents,
            progress.coverageMonthsHundredths,
            progress.savedCents,
            progress.remainingCents,
            progress.progressBasisPoints,
            progress.status,
            progress.goal.archived,
            progress.goal.createdAt,
            progress.goal.cdiPercent.takeIf { progress.goal.emergencyReserve },
            progress.yieldEstimate?.let(YieldEstimateResponse::from),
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

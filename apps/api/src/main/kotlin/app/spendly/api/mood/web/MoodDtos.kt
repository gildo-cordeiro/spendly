package app.spendly.api.mood.web

import app.spendly.api.mood.service.Mood
import app.spendly.api.mood.service.MoodAssessment
import app.spendly.api.mood.service.MoodReason
import app.spendly.api.mood.service.MoodReasonCode
import app.spendly.api.sharedaccount.domain.Profile
import io.swagger.v3.oas.annotations.media.Schema
import java.time.YearMonth

@Schema(name = "MoodReason")
data class MoodReasonResponse(
    val code: MoodReasonCode,
    @field:Schema(description = "Explicação curta, pronta para exibir") val message: String,
    @field:Schema(description = "Percentual usado em pontos-base (10000 = 100%), quando se aplica; nos motivos de meta é o menor progresso das metas afetadas", nullable = true)
    val usedBasisPoints: Long?,
)

@Schema(name = "MoodCriteria", description = "Limites usados na avaliação, em pontos-base do que foi planejado")
data class MoodCriteriaResponse(
    @field:Schema(description = "A partir daqui o humor vira preocupado") val nearLimitBasisPoints: Int,
    @field:Schema(description = "Até aqui, com tudo em dia, o humor é muito feliz") val healthyBasisPoints: Int,
    @field:Schema(description = "Quanto uma meta pode ficar abaixo do ritmo esperado até o prazo antes de preocupar")
    val goalToleranceBasisPoints: Int,
)

@Schema(name = "Mood")
data class MoodResponse(
    val month: YearMonth,
    val mood: Mood,
    @field:Schema(description = "Mensagem acolhedora do mascote, no tom do perfil (pessoal ou do casal)")
    val message: String,
    @field:Schema(description = "Por que o humor é este; sempre ao menos um item") val reasons: List<MoodReasonResponse>,
    val criteria: MoodCriteriaResponse,
) {
    companion object {
        fun from(assessment: MoodAssessment, profile: Profile) = MoodResponse(
            month = assessment.month,
            mood = assessment.mood,
            message = messageOf(assessment.mood, profile),
            reasons = assessment.reasons.map(::reasonOf),
            criteria = MoodCriteriaResponse(
                assessment.nearLimitBasisPoints,
                assessment.healthyBasisPoints,
                assessment.goalToleranceBasisPoints,
            ),
        )

        private fun messageOf(mood: Mood, profile: Profile): String = when (profile) {
            Profile.PERSONAL -> when (mood) {
                Mood.VERY_HAPPY -> "Estamos indo muito bem!"
                Mood.CALM -> "Tudo sob controle por aqui!"
                Mood.WORRIED -> "Estamos chegando perto do nosso limite."
                Mood.SAD -> "Vamos reorganizar nosso planejamento juntos?"
            }
            Profile.COUPLE -> when (mood) {
                Mood.VERY_HAPPY -> "Olha só o que conseguimos conquistar juntos!"
                Mood.CALM -> "Nosso planejamento está funcionando!"
                Mood.WORRIED -> "Que tal revisar nossos gastos deste mês?"
                Mood.SAD -> "Vamos reorganizar as contas e seguir juntos?"
            }
        }

        private fun reasonOf(reason: MoodReason) = MoodReasonResponse(
            code = reason.code,
            message = when (reason.code) {
                MoodReasonCode.NO_DATA -> "Ainda não há orçamento, plano ou receitas para avaliar o mês."
                MoodReasonCode.ON_TRACK -> "Os gastos estão dentro do planejado."
                MoodReasonCode.BUDGET_NEAR_LIMIT -> "O orçamento do mês está perto do limite."
                MoodReasonCode.BUDGET_EXCEEDED -> "O orçamento do mês foi ultrapassado."
                MoodReasonCode.PLAN_GROUP_NEAR_LIMIT -> "Um grupo do 50/30/20 está perto do limite."
                MoodReasonCode.PLAN_GROUP_EXCEEDED -> "Um grupo do 50/30/20 foi ultrapassado."
                MoodReasonCode.INCOME_NEAR_LIMIT -> "Os gastos estão perto do total de receitas do mês."
                MoodReasonCode.INCOME_EXCEEDED -> "Os gastos passaram do total de receitas do mês."
                MoodReasonCode.GOAL_BEHIND_SCHEDULE -> "Uma meta está abaixo do ritmo esperado até o prazo."
                MoodReasonCode.GOAL_OVERDUE -> "Uma meta passou do prazo sem ser alcançada."
            },
            usedBasisPoints = reason.usedBasisPoints,
        )
    }
}

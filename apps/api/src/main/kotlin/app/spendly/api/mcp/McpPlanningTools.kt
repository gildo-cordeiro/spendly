package app.spendly.api.mcp

import app.spendly.api.goal.domain.ContributionKind
import app.spendly.api.goal.service.GoalService
import app.spendly.api.goal.web.ContributionKindRequest
import app.spendly.api.goal.web.ContributionRequest
import app.spendly.api.goal.web.GoalDetailResponse
import app.spendly.api.goal.web.GoalRequest
import app.spendly.api.goal.web.GoalResponse
import app.spendly.api.goal.web.WithdrawalRequest
import app.spendly.api.goal.web.YieldAdjustmentRequest
import app.spendly.api.history.service.HistoryService
import app.spendly.api.history.web.MonthDistributionResponse
import app.spendly.api.history.web.MonthPointResponse
import app.spendly.api.planning.service.PlanningService
import app.spendly.api.planning.web.MonthlyPlanResponse
import app.spendly.api.planning.web.PlanRequest
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Profile
import jakarta.validation.Validator
import java.time.LocalDate
import java.util.UUID
import org.springframework.ai.mcp.annotation.McpTool
import org.springframework.ai.mcp.annotation.McpToolParam
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional

@Component
internal class McpPlanningTools(
    private val ownership: McpOwnership,
    private val planning: PlanningService,
    private val history: HistoryService,
    private val goals: GoalService,
    private val generation: FixedGeneration,
    private val validator: Validator,
) {

    @McpTool(
        name = "get_plan",
        description = "Planejamento 50/30/20 do mês: planejado, usado e restante por grupo, calculado pela API.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional
    fun getPlan(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = MONTH_HELP) month: String,
    ): MonthlyPlanResponse {
        val owner = ownership.resolve(profile)
        val reference = parseMonth(month)
        generation.ensureGenerated(owner, reference)
        return MonthlyPlanResponse.from(planning.indicators(owner, reference))
    }

    @McpTool(
        name = "set_plan",
        description = "Define os percentuais do mês em pontos-base (10000 = 100%); os três somam 10000. Sem os " +
            "três, vale 50/30/20 (5000, 3000, 2000).",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun setPlan(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = MONTH_HELP) month: String,
        @McpToolParam(description = "Necessidades em pontos-base", required = false) needsBasisPoints: Int?,
        @McpToolParam(description = "Desejos em pontos-base", required = false) wantsBasisPoints: Int?,
        @McpToolParam(description = "Poupança em pontos-base", required = false) savingsBasisPoints: Int?,
    ): MonthlyPlanResponse {
        val owner = ownership.resolve(profile)
        val reference = parseMonth(month)
        generation.ensureGenerated(owner, reference)
        val request = PlanRequest(needsBasisPoints, wantsBasisPoints, savingsBasisPoints).validated(validator)
        return MonthlyPlanResponse.from(planning.set(owner, reference, request.toDetails()))
    }

    @McpTool(
        name = "repeat_previous_plan",
        description = "Copia para o mês os percentuais do mês anterior.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun repeatPreviousPlan(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = MONTH_HELP) month: String,
    ): MonthlyPlanResponse {
        val owner = ownership.resolve(profile)
        val reference = parseMonth(month)
        generation.ensureGenerated(owner, reference)
        return MonthlyPlanResponse.from(planning.repeatPrevious(owner, reference))
    }

    @McpTool(
        name = "delete_plan",
        description = "Remove o planejamento do mês (volta ao padrão 50/30/20).",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = true, idempotentHint = true),
    )
    @Transactional
    fun deletePlan(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = MONTH_HELP) month: String,
    ): String {
        planning.remove(ownership.resolve(profile), parseMonth(month))
        return "Planejamento removido."
    }

    @McpTool(
        name = "get_history",
        description = "Série mês a mês (receitas, despesas e saldo) de um período, calculada pela API.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional
    fun getHistory(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Primeiro mês, AAAA-MM") from: String,
        @McpToolParam(description = "Último mês, AAAA-MM") to: String,
    ): List<MonthPointResponse> {
        val owner = ownership.resolve(profile)
        val end = parseMonth(to)
        generation.ensureGenerated(owner, end)
        return history.series(owner, parseMonth(from), end).map(MonthPointResponse::from)
    }

    @McpTool(
        name = "get_month_distribution",
        description = "Distribuição do mês por categoria e forma de pagamento, calculada pela API.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional
    fun getMonthDistribution(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = MONTH_HELP) month: String,
    ): MonthDistributionResponse {
        val owner = ownership.resolve(profile)
        val reference = parseMonth(month)
        generation.ensureGenerated(owner, reference)
        return MonthDistributionResponse.from(history.distribution(owner, reference))
    }

    @McpTool(
        name = "list_goals",
        description = "Lista as metas com valor guardado, quanto falta e progresso.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional(readOnly = true)
    fun listGoals(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "true inclui as arquivadas", required = false) includeArchived: Boolean?,
    ): List<GoalResponse> =
        goals.list(ownership.resolve(profile), includeArchived == true).map(GoalResponse::from)

    @McpTool(
        name = "get_goal",
        description = "Devolve uma meta com seus aportes.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional(readOnly = true)
    fun getGoal(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da meta") id: UUID,
    ): GoalDetailResponse = GoalDetailResponse.from(goals.get(ownership.resolve(profile), id))

    @McpTool(
        name = "create_goal",
        description = "Cria uma meta. Valor em centavos; prazo opcional. Com emergencyReserve=true cria a reserva de " +
            "emergência (uma ativa por perfil): o valor vira meses de gastos essenciais e targetCents só vale sem histórico.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = false),
    )
    @Transactional
    fun createGoal(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Nome da meta") name: String?,
        @McpToolParam(description = "Valor da meta em centavos; opcional na reserva de emergência", required = false) targetCents: Long?,
        @McpToolParam(description = "Prazo AAAA-MM-DD", required = false) deadline: LocalDate?,
        @McpToolParam(description = "true marca a meta como reserva de emergência", required = false) emergencyReserve: Boolean?,
        @McpToolParam(description = "Meses de gastos essenciais da reserva; padrão 6", required = false) reserveTargetMonths: Int?,
    ): GoalDetailResponse {
        val request = GoalRequest(name, targetCents, deadline, emergencyReserve, reserveTargetMonths).validated(validator)
        return GoalDetailResponse.from(goals.create(ownership.resolve(profile), request.toDetails()))
    }

    @McpTool(
        name = "update_goal",
        description = "Altera uma meta. Informe só o que muda.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun updateGoal(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da meta") id: UUID,
        @McpToolParam(description = "Novo nome", required = false) name: String?,
        @McpToolParam(description = "Novo valor em centavos", required = false) targetCents: Long?,
        @McpToolParam(description = "Novo prazo AAAA-MM-DD; não dá para remover o prazo por aqui", required = false) deadline: LocalDate?,
        @McpToolParam(description = "Novos meses de gastos essenciais (só na reserva de emergência)", required = false) reserveTargetMonths: Int?,
        @McpToolParam(description = "Quanto do CDI a caixinha da reserva rende, em % (padrão 100)", required = false) cdiPercent: Int?,
    ): GoalDetailResponse {
        val owner = ownership.resolve(profile)
        val current = goals.get(owner, id).progress
        val request = GoalRequest(
            name ?: current.goal.name,
            targetCents ?: current.goal.targetCents,
            deadline ?: current.goal.deadline,
            reserveTargetMonths = reserveTargetMonths,
            cdiPercent = cdiPercent,
        ).validated(validator)
        return GoalDetailResponse.from(goals.update(owner, id, request.toDetails()))
    }

    @McpTool(
        name = "archive_goal",
        description = "Arquiva uma meta.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun archiveGoal(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da meta") id: UUID,
    ): GoalDetailResponse = GoalDetailResponse.from(goals.archive(ownership.resolve(profile), id))

    @McpTool(
        name = "unarchive_goal",
        description = "Reativa uma meta arquivada.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun unarchiveGoal(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da meta") id: UUID,
    ): GoalDetailResponse = GoalDetailResponse.from(goals.unarchive(ownership.resolve(profile), id))

    @McpTool(
        name = "add_goal_contribution",
        description = "Guarda dinheiro (valor em centavos) numa meta. É uma transferência: reduz o saldo do mês, sem virar despesa.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = false),
    )
    @Transactional
    fun addGoalContribution(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da meta") id: UUID,
        @McpToolParam(description = "Valor do aporte em centavos") amountCents: Long?,
        @McpToolParam(description = "Data do aporte AAAA-MM-DD") date: LocalDate?,
    ): GoalDetailResponse {
        val request = ContributionRequest(amountCents, date).validated(validator)
        return GoalDetailResponse.from(goals.contribute(ownership.resolve(profile), id, request.amount(), request.day()))
    }

    @McpTool(
        name = "withdraw_from_goal",
        description = "Retira dinheiro (valor em centavos) de uma meta. É uma transferência: aumenta o saldo do mês, " +
            "sem virar receita. Não pode passar do guardado.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = false),
    )
    @Transactional
    fun withdrawFromGoal(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da meta") id: UUID,
        @McpToolParam(description = "Valor da retirada em centavos") amountCents: Long?,
        @McpToolParam(description = "Data da retirada AAAA-MM-DD") date: LocalDate?,
        @McpToolParam(description = "Motivo opcional", required = false) note: String?,
    ): GoalDetailResponse {
        val request = WithdrawalRequest(amountCents, date, note).validated(validator)
        return GoalDetailResponse.from(
            goals.withdraw(ownership.resolve(profile), id, request.amountCents!!, request.date!!, request.note),
        )
    }

    @McpTool(
        name = "adjust_reserve_to_balance",
        description = "Iguala a reserva de emergência ao saldo real da caixinha no banco (centavos). Rendimento a mais " +
            "vira receita Rendimento e o mesmo valor guardado, sem mudar o saldo do mês; a menos só reduz a reserva. " +
            "Confirme o saldo com o usuário antes.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = false),
    )
    @Transactional
    fun adjustReserveToBalance(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da reserva") id: UUID,
        @McpToolParam(description = "Saldo atual da caixinha no banco, em centavos") balanceCents: Long?,
        @McpToolParam(description = "Data do ajuste AAAA-MM-DD") date: LocalDate?,
    ): GoalDetailResponse {
        val request = YieldAdjustmentRequest(balanceCents, date).validated(validator)
        return GoalDetailResponse.from(
            goals.adjustToBalance(ownership.resolve(profile), id, request.balanceCents!!, request.date!!),
        )
    }

    @McpTool(
        name = "set_goal_contribution_kind",
        description = "Marca um depósito de meta como rendimento (YIELD) ou volta a depósito (DEPOSIT). Só muda a " +
            "etiqueta; valores e saldo do mês não mudam.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun setGoalContributionKind(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da meta") id: UUID,
        @McpToolParam(description = "Id da movimentação") contributionId: UUID,
        @McpToolParam(description = "DEPOSIT ou YIELD") kind: ContributionKind?,
    ): GoalDetailResponse {
        val request = ContributionKindRequest(kind).validated(validator)
        return GoalDetailResponse.from(goals.reclassify(ownership.resolve(profile), id, contributionId, request.kind!!))
    }

    @McpTool(
        name = "remove_goal_contribution",
        description = "Remove um aporte de uma meta. Confirme com o usuário antes.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = true, idempotentHint = true),
    )
    @Transactional
    fun removeGoalContribution(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da meta") id: UUID,
        @McpToolParam(description = "Id do aporte") contributionId: UUID,
    ): GoalDetailResponse =
        GoalDetailResponse.from(goals.removeContribution(ownership.resolve(profile), id, contributionId))
}

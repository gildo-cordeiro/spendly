package app.spendly.api.goal.web

import app.spendly.api.goal.service.GoalService
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.web.ActiveOwnership
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.util.UUID
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/goals")
@Tag(name = "goals")
@SecurityRequirement(name = "bearerAuth")
internal class GoalController(private val goals: GoalService) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listGoals",
        summary = "Lista as metas do perfil ativo, da mais recente para a mais antiga",
        description = "Por padrão sem as arquivadas. O progresso vem da soma dos aportes manuais.",
    )
    fun list(
        @ActiveOwnership owner: Ownership,
        @RequestParam(defaultValue = "false") includeArchived: Boolean,
    ): List<GoalResponse> =
        goals.list(owner, includeArchived).map(GoalResponse::from)

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(operationId = "createGoal", summary = "Cria uma meta no perfil ativo")
    fun create(
        @ActiveOwnership owner: Ownership,
        @Valid @RequestBody request: GoalRequest,
    ): GoalDetailResponse =
        GoalDetailResponse.from(goals.create(owner, request.toDetails()))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getGoal", summary = "Devolve uma meta com seus aportes")
    fun get(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): GoalDetailResponse = GoalDetailResponse.from(goals.get(owner, id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updateGoal", summary = "Altera nome, valor e prazo da meta")
    fun update(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @Valid @RequestBody request: GoalRequest,
    ): GoalDetailResponse =
        GoalDetailResponse.from(goals.update(owner, id, request.toDetails()))

    @PostMapping(path = ["/{id}/archive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "archiveGoal", summary = "Arquiva a meta, preservando o histórico de aportes")
    fun archive(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): GoalDetailResponse = GoalDetailResponse.from(goals.archive(owner, id))

    @PostMapping(path = ["/{id}/unarchive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "unarchiveGoal", summary = "Reativa uma meta arquivada")
    fun unarchive(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): GoalDetailResponse = GoalDetailResponse.from(goals.unarchive(owner, id))

    @PostMapping(path = ["/{id}/contributions"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "createGoalContribution",
        summary = "Guarda dinheiro na meta, tirando-o do saldo do mês",
        description = "É uma transferência: reduz o saldo do mês, sem contar como despesa.",
    )
    fun contribute(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @Valid @RequestBody request: ContributionRequest,
    ): GoalDetailResponse =
        GoalDetailResponse.from(
            goals.contribute(owner, id, request.amount(), request.day()),
        )

    @PostMapping(path = ["/{id}/withdrawals"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "createGoalWithdrawal",
        summary = "Retira dinheiro da meta, devolvendo-o ao saldo do mês",
        description = "É uma transferência: soma ao saldo do mês, sem contar como receita. Não pode passar do guardado.",
    )
    fun withdraw(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @Valid @RequestBody request: WithdrawalRequest,
    ): GoalDetailResponse =
        GoalDetailResponse.from(goals.withdraw(owner, id, request.amountCents!!, request.date!!, request.note))

    @PostMapping(path = ["/{id}/yield-adjustments"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "createGoalYieldAdjustment",
        summary = "Ajusta a reserva ao saldo real do banco",
        description = "Rendimento a mais vira receita Rendimento e o mesmo valor guardado, sem mudar o saldo do mês. " +
            "Rendimento a menos só reduz a reserva. Só vale para a reserva de emergência.",
    )
    fun adjustYield(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @Valid @RequestBody request: YieldAdjustmentRequest,
    ): GoalDetailResponse =
        GoalDetailResponse.from(goals.adjustToBalance(owner, id, request.balanceCents!!, request.date!!))

    @PutMapping(path = ["/{id}/contributions/{contributionId}/kind"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "updateGoalContributionKind",
        summary = "Marca um depósito como rendimento (ou volta a depósito)",
        description = "Só muda a etiqueta e o ponto de partida da estimativa; valores e saldo do mês não mudam.",
    )
    fun updateKind(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @PathVariable contributionId: UUID,
        @Valid @RequestBody request: ContributionKindRequest,
    ): GoalDetailResponse =
        GoalDetailResponse.from(goals.reclassify(owner, id, contributionId, request.kind!!))

    @DeleteMapping("/{id}/contributions/{contributionId}")
    @Operation(operationId = "deleteGoalContribution", summary = "Remove um aporte registrado por engano")
    fun removeContribution(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @PathVariable contributionId: UUID,
    ): GoalDetailResponse =
        GoalDetailResponse.from(goals.removeContribution(owner, id, contributionId))
}

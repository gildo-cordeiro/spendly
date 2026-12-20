package app.spendly.api.goal.web

import app.spendly.api.goal.service.GoalService
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.ProfileResolver
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.util.UUID
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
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
internal class GoalController(private val goals: GoalService, private val profiles: ProfileResolver) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listGoals",
        summary = "Lista as metas do perfil ativo, da mais recente para a mais antiga",
        description = "Por padrão sem as arquivadas. O progresso vem da soma dos aportes manuais.",
    )
    fun list(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
        @RequestParam(defaultValue = "false") includeArchived: Boolean,
    ): List<GoalResponse> =
        goals.list(profiles.resolve(jwt.userId, profile), includeArchived).map(GoalResponse::from)

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(operationId = "createGoal", summary = "Cria uma meta no perfil ativo")
    fun create(
        @AuthenticationPrincipal jwt: Jwt,
        @Valid @RequestBody request: GoalRequest,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): GoalDetailResponse =
        GoalDetailResponse.from(goals.create(profiles.resolve(jwt.userId, profile), request.toDetails()))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getGoal", summary = "Devolve uma meta com seus aportes")
    fun get(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): GoalDetailResponse = GoalDetailResponse.from(goals.get(profiles.resolve(jwt.userId, profile), id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updateGoal", summary = "Altera nome, valor e prazo da meta")
    fun update(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @Valid @RequestBody request: GoalRequest,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): GoalDetailResponse =
        GoalDetailResponse.from(goals.update(profiles.resolve(jwt.userId, profile), id, request.toDetails()))

    @PostMapping(path = ["/{id}/archive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "archiveGoal", summary = "Arquiva a meta, preservando o histórico de aportes")
    fun archive(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): GoalDetailResponse = GoalDetailResponse.from(goals.archive(profiles.resolve(jwt.userId, profile), id))

    @PostMapping(path = ["/{id}/unarchive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "unarchiveGoal", summary = "Reativa uma meta arquivada")
    fun unarchive(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): GoalDetailResponse = GoalDetailResponse.from(goals.unarchive(profiles.resolve(jwt.userId, profile), id))

    @PostMapping(path = ["/{id}/contributions"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(operationId = "createGoalContribution", summary = "Registra um aporte manual na meta")
    fun contribute(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @Valid @RequestBody request: ContributionRequest,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): GoalDetailResponse =
        GoalDetailResponse.from(
            goals.contribute(profiles.resolve(jwt.userId, profile), id, request.amount(), request.day()),
        )

    @DeleteMapping("/{id}/contributions/{contributionId}")
    @Operation(operationId = "deleteGoalContribution", summary = "Remove um aporte registrado por engano")
    fun removeContribution(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @PathVariable contributionId: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): GoalDetailResponse =
        GoalDetailResponse.from(goals.removeContribution(profiles.resolve(jwt.userId, profile), id, contributionId))
}

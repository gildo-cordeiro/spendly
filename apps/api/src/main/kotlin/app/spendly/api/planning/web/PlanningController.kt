package app.spendly.api.planning.web

import app.spendly.api.planning.service.PlanningService
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.ProfileResolver
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.time.YearMonth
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
@RequestMapping("/plans")
@Tag(name = "plans")
@SecurityRequirement(name = "bearerAuth")
internal class PlanningController(
    private val planning: PlanningService,
    private val profiles: ProfileResolver,
    private val generation: FixedGeneration,
) {

    @GetMapping(path = ["/{month}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "getMonthlyPlan",
        summary = "Planejamento 50/30/20 do mês com os indicadores por grupo",
        description = "A renda é a soma das receitas do mês. Usa os percentuais guardados para o mês " +
            "(50/30/20 se não houver) e só as parcelas que vencem nele.",
    )
    fun get(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable month: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): MonthlyPlanResponse {
        val owner = profiles.resolve(jwt.userId, profile)
        generation.ensureGenerated(owner, month)
        return MonthlyPlanResponse.from(planning.indicators(owner, month))
    }

    @PutMapping(path = ["/{month}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "setMonthlyPlan",
        summary = "Define os percentuais do mês",
        description = "Sem percentuais, vale 50/30/20. Os três juntos precisam somar 100% (INVALID_PERCENTAGES). " +
            "Cada mês guarda a própria configuração, então mudar um mês não altera os anteriores.",
    )
    fun set(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable month: YearMonth,
        @Valid @RequestBody request: PlanRequest,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): MonthlyPlanResponse {
        val owner = profiles.resolve(jwt.userId, profile)
        generation.ensureGenerated(owner, month)
        return MonthlyPlanResponse.from(planning.set(owner, month, request.toDetails()))
    }

    @PostMapping(path = ["/{month}/repeat-previous"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "repeatPreviousPlan",
        summary = "Repete no mês os percentuais do planejamento mais recente anterior a ele",
        description = "Sem planejamento anterior, responde NO_PREVIOUS_PLAN.",
    )
    fun repeatPrevious(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable month: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): MonthlyPlanResponse {
        val owner = profiles.resolve(jwt.userId, profile)
        generation.ensureGenerated(owner, month)
        return MonthlyPlanResponse.from(planning.repeatPrevious(owner, month))
    }

    @DeleteMapping("/{month}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "deleteMonthlyPlan", summary = "Volta o mês para os percentuais padrão 50/30/20")
    fun delete(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable month: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ) {
        planning.remove(profiles.resolve(jwt.userId, profile), month)
    }
}

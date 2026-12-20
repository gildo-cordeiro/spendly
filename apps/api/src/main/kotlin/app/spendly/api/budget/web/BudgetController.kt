package app.spendly.api.budget.web

import app.spendly.api.budget.service.BudgetService
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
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
@RequestMapping("/budgets")
@Tag(name = "budgets")
@SecurityRequirement(name = "bearerAuth")
internal class BudgetController(private val budgets: BudgetService, private val profiles: ProfileResolver) {

    @GetMapping(path = ["/{month}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "getBudget",
        summary = "Devolve o orçamento configurado para o mês",
        description = "Responde NOT_FOUND quando o mês não tem orçamento.",
    )
    fun get(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable month: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): BudgetResponse =
        budgets.find(profiles.resolve(jwt.userId, profile), month)?.let(BudgetResponse::from) ?: throw ApiException(ErrorCode.NOT_FOUND)

    @PutMapping(path = ["/{month}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "setBudget", summary = "Define ou altera o orçamento do mês")
    fun set(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable month: YearMonth,
        @Valid @RequestBody request: BudgetRequest,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): BudgetResponse = BudgetResponse.from(budgets.set(profiles.resolve(jwt.userId, profile), month, request.amountCents!!))

    @PostMapping(path = ["/{month}/repeat-previous"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "repeatPreviousBudget",
        summary = "Repete no mês o valor do orçamento mais recente anterior a ele",
        description = "Substitui o orçamento do mês, se houver. Sem orçamento anterior, responde NO_PREVIOUS_BUDGET.",
    )
    fun repeatPrevious(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable month: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): BudgetResponse =
        BudgetResponse.from(budgets.repeatPrevious(profiles.resolve(jwt.userId, profile), month))

    @DeleteMapping("/{month}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "deleteBudget", summary = "Remove o orçamento do mês")
    fun delete(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable month: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ) {
        budgets.remove(profiles.resolve(jwt.userId, profile), month)
    }
}

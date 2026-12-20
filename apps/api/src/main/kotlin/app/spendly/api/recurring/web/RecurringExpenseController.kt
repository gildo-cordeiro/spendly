package app.spendly.api.recurring.web

import app.spendly.api.recurring.service.RecurringExpenseService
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
@RequestMapping("/recurring-expenses")
@Tag(name = "recurring-expenses")
@SecurityRequirement(name = "bearerAuth")
internal class RecurringExpenseController(
    private val recurring: RecurringExpenseService,
    private val profiles: ProfileResolver,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listRecurringExpenses",
        summary = "Lista as despesas fixas do perfil ativo, por dia de vencimento",
        description = "Por padrão só as ativas.",
    )
    fun list(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
        @RequestParam(defaultValue = "false") includeInactive: Boolean,
    ): List<RecurringExpenseResponse> =
        recurring.list(profiles.resolve(jwt.userId, profile), includeInactive).map(RecurringExpenseResponse::from)

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(operationId = "createRecurringExpense", summary = "Cria uma despesa fixa no perfil ativo")
    fun create(
        @AuthenticationPrincipal jwt: Jwt,
        @Valid @RequestBody request: RecurringExpenseRequest,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): RecurringExpenseResponse =
        RecurringExpenseResponse.from(recurring.create(profiles.resolve(jwt.userId, profile), request.toDetails()))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getRecurringExpense", summary = "Devolve uma despesa fixa")
    fun get(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): RecurringExpenseResponse =
        RecurringExpenseResponse.from(recurring.get(profiles.resolve(jwt.userId, profile), id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updateRecurringExpense", summary = "Altera uma despesa fixa")
    fun update(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @Valid @RequestBody request: RecurringExpenseRequest,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): RecurringExpenseResponse =
        RecurringExpenseResponse.from(recurring.update(profiles.resolve(jwt.userId, profile), id, request.toDetails()))

    @PostMapping(path = ["/{id}/deactivate"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "deactivateRecurringExpense", summary = "Desativa a despesa fixa; ela sai da previsão")
    fun deactivate(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): RecurringExpenseResponse =
        RecurringExpenseResponse.from(recurring.setActive(profiles.resolve(jwt.userId, profile), id, false))

    @PostMapping(path = ["/{id}/activate"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "activateRecurringExpense", summary = "Reativa uma despesa fixa desativada")
    fun activate(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): RecurringExpenseResponse =
        RecurringExpenseResponse.from(recurring.setActive(profiles.resolve(jwt.userId, profile), id, true))
}

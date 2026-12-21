package app.spendly.api.income.web

import app.spendly.api.income.service.IncomeService
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.ProfileResolver
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.time.YearMonth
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
@RequestMapping("/incomes")
@Tag(name = "incomes")
@SecurityRequirement(name = "bearerAuth")
internal class IncomeController(
    private val incomes: IncomeService,
    private val profiles: ProfileResolver,
    private val generation: FixedGeneration,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listIncomes",
        summary = "Lista as receitas do mês de referência, da mais recente para a mais antiga",
    )
    fun list(@AuthenticationPrincipal jwt: Jwt,
        @RequestParam month: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): List<IncomeResponse> {
        val owner = profiles.resolve(jwt.userId, profile)
        generation.ensureGenerated(owner, month)
        return incomes.list(owner, month).map(IncomeResponse::from)
    }

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(operationId = "createIncome", summary = "Registra uma receita do usuário logado")
    fun create(@AuthenticationPrincipal jwt: Jwt,
        @Valid @RequestBody request: IncomeRequest,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): IncomeResponse =
        IncomeResponse.from(incomes.create(profiles.resolve(jwt.userId, profile), request.toDetails()))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getIncome", summary = "Devolve uma receita")
    fun get(@AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): IncomeResponse =
        IncomeResponse.from(incomes.get(profiles.resolve(jwt.userId, profile), id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updateIncome", summary = "Altera uma receita")
    fun update(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @Valid @RequestBody request: IncomeRequest,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): IncomeResponse = IncomeResponse.from(incomes.update(profiles.resolve(jwt.userId, profile), id, request.toDetails()))

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "deleteIncome", summary = "Exclui uma receita")
    fun delete(@AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ) {
        incomes.delete(profiles.resolve(jwt.userId, profile), id)
    }
}

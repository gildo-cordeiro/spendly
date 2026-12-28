package app.spendly.api.income.web

import app.spendly.api.income.service.IncomeService
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.web.ActiveOwnership
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.time.YearMonth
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
@RequestMapping("/incomes")
@Tag(name = "incomes")
@SecurityRequirement(name = "bearerAuth")
internal class IncomeController(
    private val incomes: IncomeService,
    private val generation: FixedGeneration,
    private val responses: IncomeResponses,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listIncomes",
        summary = "Lista as receitas do mês de referência, da mais recente para a mais antiga",
    )
    fun list(@ActiveOwnership owner: Ownership,
        @RequestParam month: YearMonth,
    ): List<IncomeResponse> {
        generation.ensureGenerated(owner, month)
        return responses.of(incomes.list(owner, month))
    }

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(operationId = "createIncome", summary = "Registra uma receita do usuário logado")
    fun create(@ActiveOwnership owner: Ownership,
        @Valid @RequestBody request: IncomeRequest,
    ): IncomeResponse =
        responses.of(incomes.create(owner, request.toDetails()))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getIncome", summary = "Devolve uma receita")
    fun get(@ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): IncomeResponse =
        responses.of(incomes.get(owner, id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updateIncome", summary = "Altera uma receita")
    fun update(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @Valid @RequestBody request: IncomeRequest,
    ): IncomeResponse = responses.of(incomes.update(owner, id, request.toDetails()))

    @PostMapping(path = ["/{id}/received"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "markIncomeReceived",
        summary = "Marca como já recebida uma receita com data futura, para o saldo da conta contá-la hoje",
    )
    fun markReceived(@ActiveOwnership owner: Ownership, @PathVariable id: UUID): IncomeResponse =
        responses.of(incomes.markReceived(owner, id))

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "deleteIncome", summary = "Exclui uma receita")
    fun delete(@ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ) {
        incomes.delete(owner, id)
    }
}

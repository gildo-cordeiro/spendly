package app.spendly.api.expense.web

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.expense.service.CardFilter
import app.spendly.api.expense.service.ExpenseService
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.web.ActiveOwnership
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.time.LocalDate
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
@RequestMapping("/expenses")
@Tag(name = "expenses")
@SecurityRequirement(name = "bearerAuth")
internal class ExpenseController(
    private val expenses: ExpenseService,
    private val responses: ExpenseResponses,
    private val generation: FixedGeneration,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listExpenses",
        summary = "Lista as despesas com parcela vencendo no mês, da compra mais recente para a mais antiga",
        description = "Despesas do perfil ativo (pessoal ou casal). Cada item traz a parcela do mês; compra à " +
            "vista entra no mês da compra.",
    )
    fun list(
        @ActiveOwnership owner: Ownership,
        @RequestParam month: YearMonth,
        @RequestParam(required = false) categoryId: UUID?,
        @RequestParam(required = false) paymentMethod: PaymentMethod?,
        @RequestParam(required = false) cardId: UUID?,
        @RequestParam(required = false) withoutCard: Boolean?,
    ): List<MonthlyExpenseResponse> {
        if (cardId != null && withoutCard == true) throw ApiException(ErrorCode.VALIDATION_FAILED)
        val cardFilter = when {
            cardId != null -> CardFilter.Card(cardId)
            withoutCard == true -> CardFilter.None
            else -> null
        }
        generation.ensureGenerated(owner, month)
        return responses.ofMonth(expenses.list(owner, month, categoryId, paymentMethod, cardFilter))
    }

    @GetMapping(path = ["/daily"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listDailyExpenses",
        summary = "Lista as tarefas do dia: parcelas que vencem na data e despesas compradas nela",
        description = "O dia de registro não conta: só a data da compra e o vencimento. Despesa comprada na data " +
            "sem parcela vencendo nela vem com a 1ª parcela. Da compra mais recente para a mais antiga.",
    )
    fun daily(
        @ActiveOwnership owner: Ownership,
        @RequestParam date: LocalDate,
    ): List<MonthlyExpenseResponse> {
        generation.ensureGenerated(owner)
        return responses.ofMonth(expenses.daily(owner, date))
    }

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "createExpense",
        summary = "Registra uma despesa no perfil ativo, em nome do usuário logado",
        description = "A categoria precisa ser do mesmo perfil e estar ativa (INVALID_CATEGORY). As parcelas são " +
            "geradas na mesma operação.",
    )
    fun create(
        @ActiveOwnership owner: Ownership,
        @Valid @RequestBody request: ExpenseRequest,
    ): ExpenseResponse = responses.of(expenses.create(owner, request.toDetails()))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getExpense", summary = "Devolve uma despesa")
    fun get(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): ExpenseResponse = responses.of(expenses.get(owner, id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "updateExpense",
        summary = "Altera uma despesa",
        description = "Pode manter uma categoria que foi arquivada depois, mas não trocar por outra arquivada. " +
            "Mudar valor, data ou nº de parcelas refaz as parcelas e responde EXPENSE_HAS_PAID_INSTALLMENTS " +
            "se alguma já estiver paga. Ao refazer, as parcelas usam o fechamento e o vencimento atuais do cartão.",
    )
    fun update(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @Valid @RequestBody request: ExpenseRequest,
    ): ExpenseResponse = responses.of(expenses.update(owner, id, request.toDetails()))

    @PostMapping(path = ["/{id}/move"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "moveExpense",
        summary = "Move a despesa do perfil ativo para o outro perfil (pessoal ou casal)",
        description = "Mantém valor, data, parcelas e status de pagamento. A categoria e o cartão passam a ser os do " +
            "perfil de destino (veja o corpo). Despesa do casal só pode ser movida por quem a registrou " +
            "(FORBIDDEN); despesa fixa não se move (CONFLICT); sem conta compartilhada o destino casal responde " +
            "FORBIDDEN. Trocar o cartão refaz as parcelas e responde EXPENSE_HAS_PAID_INSTALLMENTS se alguma " +
            "estiver paga.",
    )
    fun move(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @Valid @RequestBody request: MoveExpenseRequest,
    ): ExpenseResponse = responses.of(expenses.move(owner, id, request.targetProfile!!, request.categoryId, request.cardId))

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "deleteExpense",
        summary = "Exclui uma despesa e suas parcelas",
        description = "Com parcela paga, responde EXPENSE_HAS_PAID_INSTALLMENTS para não perder o histórico.",
    )
    fun delete(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ) {
        expenses.delete(owner, id)
    }

    @PostMapping(path = ["/{id}/installments/{number}/pay"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "payInstallment", summary = "Marca a parcela como paga")
    fun payInstallment(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @PathVariable number: Int,
    ): ExpenseResponse =
        responses.of(expenses.markInstallment(owner, id, number, paid = true))

    @PostMapping(path = ["/{id}/installments/{number}/unpay"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "unpayInstallment", summary = "Volta a parcela para pendente")
    fun unpayInstallment(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @PathVariable number: Int,
    ): ExpenseResponse =
        responses.of(expenses.markInstallment(owner, id, number, paid = false))
}

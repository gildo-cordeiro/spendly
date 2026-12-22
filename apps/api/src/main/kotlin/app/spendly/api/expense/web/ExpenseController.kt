package app.spendly.api.expense.web

import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.expense.service.ExpenseService
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.ProfileResolver
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.time.LocalDate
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
@RequestMapping("/expenses")
@Tag(name = "expenses")
@SecurityRequirement(name = "bearerAuth")
internal class ExpenseController(
    private val expenses: ExpenseService,
    private val responses: ExpenseResponses,
    private val profiles: ProfileResolver,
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
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam month: YearMonth,
        @RequestParam(required = false) categoryId: UUID?,
        @RequestParam(required = false) paymentMethod: PaymentMethod?,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): List<MonthlyExpenseResponse> {
        val owner = profiles.resolve(jwt.userId, profile)
        generation.ensureGenerated(owner, month)
        return responses.ofMonth(expenses.list(owner, month, categoryId, paymentMethod))
    }

    @GetMapping(path = ["/daily"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listDailyExpenses",
        summary = "Lista as tarefas do dia: parcelas que vencem na data e despesas registradas nela",
        description = "Registro no dia é contado no fuso America/Fortaleza. Despesa registrada no dia sem parcela " +
            "vencendo nele vem com a 1ª parcela. Da compra mais recente para a mais antiga.",
    )
    fun daily(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam date: LocalDate,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): List<MonthlyExpenseResponse> {
        val owner = profiles.resolve(jwt.userId, profile)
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
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
        @Valid @RequestBody request: ExpenseRequest,
    ): ExpenseResponse = responses.of(expenses.create(profiles.resolve(jwt.userId, profile), request.toDetails()))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getExpense", summary = "Devolve uma despesa")
    fun get(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): ExpenseResponse = responses.of(expenses.get(profiles.resolve(jwt.userId, profile), id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "updateExpense",
        summary = "Altera uma despesa",
        description = "Pode manter uma categoria que foi arquivada depois, mas não trocar por outra arquivada. " +
            "Mudar valor, data ou nº de parcelas refaz as parcelas e responde EXPENSE_HAS_PAID_INSTALLMENTS " +
            "se alguma já estiver paga. Ao refazer, as parcelas usam o fechamento e o vencimento atuais do cartão.",
    )
    fun update(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
        @Valid @RequestBody request: ExpenseRequest,
    ): ExpenseResponse = responses.of(expenses.update(profiles.resolve(jwt.userId, profile), id, request.toDetails()))

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "deleteExpense",
        summary = "Exclui uma despesa e suas parcelas",
        description = "Com parcela paga, responde EXPENSE_HAS_PAID_INSTALLMENTS para não perder o histórico.",
    )
    fun delete(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ) {
        expenses.delete(profiles.resolve(jwt.userId, profile), id)
    }

    @PostMapping(path = ["/{id}/installments/{number}/pay"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "payInstallment", summary = "Marca a parcela como paga")
    fun payInstallment(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @PathVariable number: Int,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): ExpenseResponse =
        responses.of(expenses.markInstallment(profiles.resolve(jwt.userId, profile), id, number, paid = true))

    @PostMapping(path = ["/{id}/installments/{number}/unpay"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "unpayInstallment", summary = "Volta a parcela para pendente")
    fun unpayInstallment(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @PathVariable number: Int,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): ExpenseResponse =
        responses.of(expenses.markInstallment(profiles.resolve(jwt.userId, profile), id, number, paid = false))
}

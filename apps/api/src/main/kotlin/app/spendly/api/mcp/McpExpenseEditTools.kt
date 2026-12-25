package app.spendly.api.mcp

import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.expense.service.ExpenseService
import app.spendly.api.expense.web.ExpenseResponse
import app.spendly.api.expense.web.ExpenseResponses
import app.spendly.api.expense.web.MonthlyExpenseResponse
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Profile
import jakarta.validation.Validator
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.ai.mcp.annotation.McpTool
import org.springframework.ai.mcp.annotation.McpToolParam
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional

@Component
internal class McpExpenseEditTools(
    private val ownership: McpOwnership,
    private val expenses: ExpenseService,
    private val responses: ExpenseResponses,
    private val generation: FixedGeneration,
    private val validator: Validator,
) {

    @McpTool(
        name = "get_expense",
        description = "Devolve uma despesa com todas as parcelas e se cada uma está paga.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional(readOnly = true)
    fun getExpense(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da despesa") id: UUID,
    ): ExpenseResponse = responses.of(expenses.get(ownership.resolve(profile), id))

    @McpTool(
        name = "list_daily_expenses",
        description = "Lista as despesas do dia: o que vence na data e o que foi comprado nela.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional
    fun listDailyExpenses(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Data, AAAA-MM-DD") date: LocalDate,
    ): List<MonthlyExpenseResponse> {
        val owner = ownership.resolve(profile)
        generation.ensureGenerated(owner, YearMonth.from(date))
        return responses.ofMonth(expenses.daily(owner, date))
    }

    @McpTool(
        name = "update_expense",
        description = "Altera uma despesa. Informe só o que muda; o resto continua como está. Para incluir parcelas " +
            "anteriores de uma compra já em andamento, diminua firstInstallmentNumber (e ajuste date para a da " +
            "primeira parcela). As parcelas são refeitas. Mudar valor, data, número de parcelas ou cartão refaz as parcelas e é recusado " +
            "se alguma já estiver paga. Em despesa fixa, recurringScope escolhe THIS ou THIS_AND_FOLLOWING.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun updateExpense(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da despesa") id: UUID,
        @McpToolParam(description = "Campos a alterar; os omitidos não mudam. Campos como em create_expense.")
        changes: ExpenseInput,
    ): ExpenseResponse {
        val owner = ownership.resolve(profile)
        val current = expenses.get(owner, id)
        val details = current.mergedWith(changes, responses.of(current).recurringUntil).toValidRequest(validator).toDetails()
        return responses.of(expenses.update(owner, id, details))
    }

    @McpTool(
        name = "delete_expense",
        description = "Exclui uma despesa e suas parcelas. Não tem volta e é recusado se houver parcela paga. " +
            "Confirme com o usuário antes.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = true, idempotentHint = true),
    )
    @Transactional
    fun deleteExpense(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da despesa") id: UUID,
    ): String {
        expenses.delete(ownership.resolve(profile), id)
        return "Despesa excluída."
    }

    @McpTool(
        name = "pay_installment",
        description = "Marca uma parcela da despesa como paga.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun payInstallment(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da despesa") id: UUID,
        @McpToolParam(description = "Número da parcela (1 em compra à vista)") number: Int,
    ): ExpenseResponse = responses.of(expenses.markInstallment(ownership.resolve(profile), id, number, true))

    @McpTool(
        name = "unpay_installment",
        description = "Desfaz o pagamento de uma parcela.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun unpayInstallment(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da despesa") id: UUID,
        @McpToolParam(description = "Número da parcela") number: Int,
    ): ExpenseResponse = responses.of(expenses.markInstallment(ownership.resolve(profile), id, number, false))

    @McpTool(
        name = "move_expense",
        description = "Move uma despesa do perfil informado para o outro (PERSONAL ↔ COUPLE). Despesa fixa não move.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = false),
    )
    @Transactional
    fun moveExpense(
        @McpToolParam(description = "Perfil onde a despesa está hoje: PERSONAL ou COUPLE") profile: Profile?,
        @McpToolParam(description = "Id da despesa") id: UUID,
        @McpToolParam(description = "Perfil de destino") targetProfile: Profile,
        @McpToolParam(description = "Categoria do destino; sem ela usa (ou cria) a de mesmo nome", required = false)
        categoryId: UUID?,
        @McpToolParam(description = "Cartão do destino; sem ele usa o de mesmo nome, se houver", required = false)
        cardId: UUID?,
    ): ExpenseResponse =
        responses.of(expenses.move(ownership.resolve(profile), id, targetProfile, categoryId, cardId))

    private fun Expense.mergedWith(changes: ExpenseInput, currentUntil: YearMonth?): ExpenseInput {
        val method = changes.paymentMethod ?: paymentMethod
        val newAmount = changes.amountCents != null
        return ExpenseInput(
            description = changes.description ?: description,
            amountCents = changes.amountCents ?: amountCents,
            categoryId = changes.categoryId ?: categoryId,
            paymentMethod = method,
            date = changes.date ?: date,
            installmentCount = changes.installmentCount ?: installmentCount,
            firstInstallmentNumber = changes.firstInstallmentNumber ?: firstInstallmentNumber,
            amountIsPerInstallment = newAmount && changes.amountIsPerInstallment == true,
            cardId = if (method == PaymentMethod.CREDIT) changes.cardId ?: cardId else null,
            recurring = changes.recurring ?: true.takeIf { changes.recurringScope != null && recurringExpenseId != null },
            recurringScope = changes.recurringScope,
            recurringUntil = changes.recurringUntil ?: currentUntil,
            paidBy = changes.paidBy,
            note = changes.note ?: note,
        )
    }
}

package app.spendly.api.mcp

import app.spendly.api.income.service.IncomeService
import app.spendly.api.income.web.IncomeRequest
import app.spendly.api.income.web.IncomeResponse
import app.spendly.api.income.web.IncomeResponses
import app.spendly.api.recurring.domain.RecurringScope
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Profile
import jakarta.validation.Validator
import java.time.LocalDate
import java.util.UUID
import org.springframework.ai.mcp.annotation.McpTool
import org.springframework.ai.mcp.annotation.McpToolParam
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional

@Component
internal class McpIncomeTools(
    private val ownership: McpOwnership,
    private val incomes: IncomeService,
    private val generation: FixedGeneration,
    private val responses: IncomeResponses,
    private val validator: Validator,
) {

    @McpTool(
        name = "list_incomes",
        description = "Lista as receitas do mês de referência, da mais recente para a mais antiga.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional
    fun listIncomes(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = MONTH_HELP) month: String,
    ): List<IncomeResponse> {
        val owner = ownership.resolve(profile)
        val reference = parseMonth(month)
        generation.ensureGenerated(owner, reference)
        return responses.of(incomes.list(owner, reference))
    }

    @McpTool(
        name = "update_income",
        description = "Altera uma receita. Informe só o que muda. Em receita fixa, recurringScope escolhe " +
            "THIS (só este mês) ou THIS_AND_FOLLOWING.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun updateIncome(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da receita") id: UUID,
        @McpToolParam(description = "Nova descrição", required = false) description: String?,
        @McpToolParam(description = "Novo valor em centavos", required = false) amountCents: Long?,
        @McpToolParam(description = "Nova data, AAAA-MM-DD; sem referenceMonth, o mês de referência passa a ser o da nova data", required = false) date: LocalDate?,
        @McpToolParam(description = "Nova categoria de receita", required = false) categoryId: UUID?,
        @McpToolParam(description = "Mês de referência AAAA-MM", required = false) referenceMonth: String?,
        @McpToolParam(description = "true/false para tornar fixa ou deixar de ser", required = false)
        recurring: Boolean?,
        @McpToolParam(description = "THIS ou THIS_AND_FOLLOWING", required = false) recurringScope: RecurringScope?,
        @McpToolParam(description = "Mês AAAA-MM do último lançamento da receita fixa; sem ele mantém o limite atual", required = false)
        recurringUntil: String?,
    ): IncomeResponse {
        val owner = ownership.resolve(profile)
        val current = incomes.get(owner, id)
        val request = IncomeRequest(
            description = description ?: current.description,
            amountCents = amountCents ?: current.amountCents,
            date = date ?: current.date,
            referenceMonth = referenceMonth?.let(::parseMonth) ?: if (date != null) null else current.referenceMonth,
            categoryId = categoryId ?: current.categoryId,
            recurring = recurring ?: true.takeIf { recurringScope != null && current.recurringIncomeId != null },
            recurringScope = recurringScope,
            recurringUntil = recurringUntil?.let(::parseMonth) ?: responses.of(current).recurringUntil,
        )
        return responses.of(incomes.update(owner, id, request.validated(validator).toDetails()))
    }

    @McpTool(
        name = "delete_income",
        description = "Exclui uma receita. Não tem volta; confirme com o usuário antes.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = true, idempotentHint = true),
    )
    @Transactional
    fun deleteIncome(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da receita") id: UUID,
    ): String {
        incomes.delete(ownership.resolve(profile), id)
        return "Receita excluída."
    }
}

package app.spendly.api.mcp

import app.spendly.api.card.domain.CardBrand
import app.spendly.api.card.service.CardInvoiceService
import app.spendly.api.card.service.CardService
import app.spendly.api.card.web.CardInvoiceResponse
import app.spendly.api.card.web.CardRequest
import app.spendly.api.card.web.CardResponse
import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.service.CategoryService
import app.spendly.api.category.web.CategoryRequest
import app.spendly.api.category.web.CategoryResponse
import app.spendly.api.category.web.CategorySpendingResponse
import app.spendly.api.installment.service.InstallmentScheduleService
import app.spendly.api.installment.web.InstallmentScheduleResponse
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.SharedAccountService
import jakarta.validation.Validator
import java.util.UUID
import org.springframework.ai.mcp.annotation.McpTool
import org.springframework.ai.mcp.annotation.McpToolParam
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional


@Component
internal class McpCatalogTools(
    private val ownership: McpOwnership,
    private val categories: CategoryService,
    private val cards: CardService,
    private val invoices: CardInvoiceService,
    private val sharedAccount: SharedAccountService,
    private val generation: FixedGeneration,
    private val schedules: InstallmentScheduleService,
    private val validator: Validator,
) {

    @McpTool(
        name = "list_couple_members",
        description = "Lista as duas pessoas do casal (id e nome). Use o id como paidBy ao lançar uma despesa do " +
            "casal paga pelo outro.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional(readOnly = true)
    fun listCoupleMembers(): List<CoupleMember> =
        sharedAccount.find(ownership.currentUserId()).members.map { CoupleMember(it.user.id, it.user.name) }

    data class CoupleMember(val id: UUID, val name: String)

    @McpTool(
        name = "create_category",
        description = "Cria uma categoria. De despesa, informe budgetGroup (NEEDS, WANTS, SAVINGS ou UNCLASSIFIED).",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = false),
    )
    @Transactional
    fun createCategory(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Nome") name: String?,
        @McpToolParam(description = "Cor #RRGGBB") color: String?,
        @McpToolParam(description = "Ícone: nome do Material Symbols, como home ou pets") icon: String?,
        @McpToolParam(description = "Grupo 50/30/20; obrigatório em categoria de despesa", required = false)
        budgetGroup: BudgetGroup?,
        @McpToolParam(description = "EXPENSE (padrão) ou INCOME", required = false) kind: CategoryKind?,
        @McpToolParam(description = "Limite de gasto mensal em centavos (avisa em 80% e ao estourar)", required = false)
        monthlyLimitCents: Long?,
    ): CategoryResponse {
        val request = CategoryRequest(name, color, icon, budgetGroup, kind, monthlyLimitCents).validated(validator)
        return CategoryResponse.from(categories.create(ownership.resolve(profile), request.toDetails()))
    }

    @McpTool(
        name = "update_category",
        description = "Altera uma categoria. Informe só o que muda; o tipo não muda.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun updateCategory(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da categoria") id: UUID,
        @McpToolParam(description = "Novo nome", required = false) name: String?,
        @McpToolParam(description = "Nova cor #RRGGBB", required = false) color: String?,
        @McpToolParam(description = "Novo ícone", required = false) icon: String?,
        @McpToolParam(description = "Novo grupo 50/30/20", required = false) budgetGroup: BudgetGroup?,
        @McpToolParam(description = "Novo limite mensal em centavos; 0 remove o limite", required = false)
        monthlyLimitCents: Long?,
    ): CategoryResponse {
        val owner = ownership.resolve(profile)
        val current = categories.get(owner, id)
        val request = CategoryRequest(
            name ?: current.name,
            color ?: current.color,
            icon ?: current.icon,
            budgetGroup ?: current.budgetGroup,
            null,
            monthlyLimitCents,
        ).validated(validator)
        val details = request.toDetails(existingKind = current.kind, existingLimitCents = current.monthlyLimitCents)
        return CategoryResponse.from(categories.update(owner, id, details))
    }

    @McpTool(name = "archive_category", description = "Arquiva uma categoria (some das listas; despesas continuam).", annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true))
    @Transactional
    fun archiveCategory(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da categoria") id: UUID,
    ): CategoryResponse = CategoryResponse.from(categories.archive(ownership.resolve(profile), id))

    @McpTool(name = "unarchive_category", description = "Reativa uma categoria arquivada.", annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true))
    @Transactional
    fun unarchiveCategory(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da categoria") id: UUID,
    ): CategoryResponse = CategoryResponse.from(categories.unarchive(ownership.resolve(profile), id))

    @McpTool(
        name = "delete_category",
        description = "Exclui uma categoria. Se houver despesas nela, informe moveExpensesTo (outra categoria) ou " +
            "a API recusa. Não tem volta; confirme com o usuário antes.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = true, idempotentHint = true),
    )
    @Transactional
    fun deleteCategory(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da categoria") id: UUID,
        @McpToolParam(description = "Categoria que recebe as despesas", required = false) moveExpensesTo: UUID?,
    ): String {
        categories.delete(ownership.resolve(profile), id, moveExpensesTo)
        return "Categoria excluída."
    }

    @McpTool(
        name = "get_category_spending",
        description = "Gasto do mês por categoria (soma das parcelas que vencem no mês), calculado pela API.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional
    fun getCategorySpending(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = MONTH_HELP) month: String,
    ): List<CategorySpendingResponse> {
        val owner = ownership.resolve(profile)
        val reference = parseMonth(month)
        generation.ensureGenerated(owner, reference)
        return categories.spending(owner, reference).map(CategorySpendingResponse::from)
    }

    @McpTool(
        name = "create_card",
        description = "Cadastra um cartão de crédito com dia de fechamento e de vencimento da fatura. " +
            "Nunca informe o número completo, só os 4 últimos dígitos.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = false),
    )
    @Transactional
    fun createCard(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Nome do cartão") name: String?,
        @McpToolParam(description = "Bandeira") brand: CardBrand?,
        @McpToolParam(description = "Cor #RRGGBB") color: String?,
        @McpToolParam(description = "Dia de fechamento da fatura (1 a 31)") closingDay: Int?,
        @McpToolParam(description = "Dia de vencimento da fatura (1 a 31)") dueDay: Int?,
        @McpToolParam(description = "4 últimos dígitos", required = false) lastDigits: String?,
    ): CardResponse {
        val request = CardRequest(name, brand, lastDigits, color, closingDay, dueDay).validated(validator)
        return CardResponse.from(cards.create(ownership.resolve(profile), request.toDetails()))
    }

    @McpTool(
        name = "update_card",
        description = "Altera um cartão. Informe só o que muda. Mudar fechamento ou vencimento vale para compras " +
            "novas; as parcelas já lançadas não mudam.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun updateCard(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id do cartão") id: UUID,
        @McpToolParam(description = "Novo nome", required = false) name: String?,
        @McpToolParam(description = "Nova bandeira", required = false) brand: CardBrand?,
        @McpToolParam(description = "Nova cor #RRGGBB", required = false) color: String?,
        @McpToolParam(description = "Novo dia de fechamento", required = false) closingDay: Int?,
        @McpToolParam(description = "Novo dia de vencimento", required = false) dueDay: Int?,
        @McpToolParam(description = "Novos 4 últimos dígitos; não dá para apagar", required = false) lastDigits: String?,
    ): CardResponse {
        val owner = ownership.resolve(profile)
        val current = cards.get(owner, id)
        val request = CardRequest(
            name ?: current.name,
            brand ?: current.brand,
            lastDigits ?: current.lastDigits,
            color ?: current.color,
            closingDay ?: current.closingDay,
            dueDay ?: current.dueDay,
        ).validated(validator)
        return CardResponse.from(cards.update(owner, id, request.toDetails()))
    }

    @McpTool(name = "archive_card", description = "Arquiva um cartão.", annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true))
    @Transactional
    fun archiveCard(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id do cartão") id: UUID,
    ): CardResponse = CardResponse.from(cards.archive(ownership.resolve(profile), id))

    @McpTool(name = "unarchive_card", description = "Reativa um cartão arquivado.", annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true))
    @Transactional
    fun unarchiveCard(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id do cartão") id: UUID,
    ): CardResponse = CardResponse.from(cards.unarchive(ownership.resolve(profile), id))

    @McpTool(
        name = "pay_card_invoice",
        description = "Marca como pagas todas as parcelas do cartão que vencem no mês da fatura. A fatura é " +
            "identificada pelo mês de vencimento. Parcelas já pagas ficam como estão; installmentCount diz " +
            "quantas passaram a pagas.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun payCardInvoice(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id do cartão") id: UUID,
        @McpToolParam(description = "Mês de vencimento da fatura, AAAA-MM") month: String,
    ): CardInvoiceResponse = setInvoicePaid(profile, id, month, paid = true)

    @McpTool(
        name = "unpay_card_invoice",
        description = "Desfaz o pagamento da fatura do mês: volta a pendente só as parcelas que o pagamento da " +
            "fatura marcou; as que já estavam pagas antes continuam pagas.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = true),
    )
    @Transactional
    fun unpayCardInvoice(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id do cartão") id: UUID,
        @McpToolParam(description = "Mês de vencimento da fatura, AAAA-MM") month: String,
    ): CardInvoiceResponse = setInvoicePaid(profile, id, month, paid = false)

    private fun setInvoicePaid(profile: Profile?, id: UUID, month: String, paid: Boolean) =
        CardInvoiceResponse(id, parseMonth(month), invoices.setPaid(ownership.resolve(profile), id, parseMonth(month), paid))

    @McpTool(
        name = "get_installment_schedule",
        description = "Parcelas por mês de um perfil: quanto vence em cada mês, quando cada compra parcelada acaba e " +
            "quanto isso libera no mês seguinte. Compras já quitadas ficam de fora.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional(readOnly = true)
    fun getInstallmentSchedule(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Mês inicial AAAA-MM; padrão é o mês atual", required = false) from: String?,
        @McpToolParam(description = "Quantidade de meses de 1 a 60; sem valor, vai até a última parcela", required = false)
        months: Int?,
    ): InstallmentScheduleResponse =
        InstallmentScheduleResponse.from(schedules.schedule(ownership.resolve(profile), from?.let(::parseMonth), months))
}

package app.spendly.api.mcp

import app.spendly.api.balance.service.AccountBalanceService
import app.spendly.api.balance.service.SalaryDaysService
import app.spendly.api.balance.web.SalaryDaysResponse
import app.spendly.api.balance.web.AccountBalanceResponse
import app.spendly.api.card.service.CardService
import app.spendly.api.card.web.CardResponse
import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.service.CategoryService
import app.spendly.api.category.web.CategoryResponse
import app.spendly.api.expense.domain.ExpenseDetails
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.service.ExpenseService
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.expense.web.ExpenseResponse
import app.spendly.api.expense.web.ExpenseResponses
import app.spendly.api.expense.web.MonthlyExpenseResponse
import app.spendly.api.income.service.IncomeService
import app.spendly.api.income.web.IncomeRequest
import app.spendly.api.income.web.IncomeResponse
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.summary.service.MonthlySummaryService
import app.spendly.api.summary.web.MonthlySummaryResponse
import jakarta.validation.Validator
import java.time.LocalDate
import org.springframework.ai.mcp.annotation.McpTool
import org.springframework.ai.mcp.annotation.McpToolParam
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional

private const val MAX_BATCH = 100

internal const val PROFILE_HELP = "Perfil: PERSONAL (pessoal) ou COUPLE (casal). Pergunte ao usuário se ele não disse."

@Component
internal class SpendlyMcpTools(
    private val ownership: McpOwnership,
    private val categories: CategoryService,
    private val cards: CardService,
    private val expenses: ExpenseService,
    private val expenseRepository: ExpenseRepository,
    private val responses: ExpenseResponses,
    private val incomes: IncomeService,
    private val accountBalances: AccountBalanceService,
    private val salaryDays: SalaryDaysService,
    private val summaries: MonthlySummaryService,
    private val generation: FixedGeneration,
    private val validator: Validator,
    private val jdbc: JdbcTemplate,
) {

    @McpTool(
        name = "list_categories",
        description = "Lista as categorias ativas de despesa ou de receita de um perfil. Chame antes de lançar para " +
            "obter o categoryId certo.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional(readOnly = true)
    fun listCategories(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "EXPENSE (padrão) ou INCOME", required = false) kind: CategoryKind?,
        @McpToolParam(description = "true inclui as arquivadas", required = false) includeArchived: Boolean?,
    ): List<CategoryResponse> = categories.list(
        ownership.resolve(profile), includeArchived == true, kind ?: CategoryKind.EXPENSE,
    ).map(CategoryResponse::from)

    @McpTool(
        name = "list_cards",
        description = "Lista os cartões de crédito ativos de um perfil, com dia de fechamento e de vencimento. " +
            "Use o id como cardId em compras no crédito, por exemplo ao lançar uma fatura.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional(readOnly = true)
    fun listCards(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "true inclui os arquivados", required = false) includeArchived: Boolean?,
    ): List<CardResponse> = cards.list(ownership.resolve(profile), includeArchived == true).map(CardResponse::from)

    @McpTool(
        name = "list_expenses",
        description = "Lista as despesas com parcela vencendo no mês. Use antes de lançar uma fatura ou várias " +
            "compras, para não duplicar o que já foi registrado (inclusive por notificação do banco).",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional
    fun listExpenses(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Mês no formato AAAA-MM, por exemplo 2026-12") month: String,
    ): List<MonthlyExpenseResponse> {
        val owner = ownership.resolve(profile)
        val reference = parseMonth(month)
        generation.ensureGenerated(owner, reference)
        return responses.ofMonth(expenses.list(owner, reference, null, null))
    }

    @McpTool(
        name = "create_expense",
        description = "Lança uma despesa, à vista ou parcelada. Valores sempre em centavos (R$ 45,90 = 4590). " +
            "Registra em nome do usuário logado, no perfil informado.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = false),
    )
    @Transactional
    fun createExpense(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = EXPENSE_HELP) expense: ExpenseInput,
        @McpToolParam(description = CONFIRM_HELP, required = false) confirmDuplicates: Boolean?,
    ): ExpenseResponse {
        val owner = ownership.resolve(profile)
        val details = expense.toValidRequest(validator).toDetails()
        serializeLaunches(owner)
        if (confirmDuplicates != true) rejectDuplicates(owner, listOf(details))
        return responses.of(expenses.create(owner, details))
    }

    @McpTool(
        name = "create_expenses",
        description = "Lança várias despesas de uma vez no mesmo perfil, tudo ou nada: se uma falhar, nenhuma é " +
            "salva. Serve para as compras extraídas de uma fatura. Mostre a lista ao usuário e peça confirmação " +
            "antes de chamar. Para compra no crédito informe o cardId; para compra parcelada em andamento (ex.: " +
            "parcela 3 de 10) informe installmentCount e firstInstallmentNumber.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = false),
    )
    @Transactional
    fun createExpenses(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "De 1 a $MAX_BATCH despesas. $EXPENSE_HELP") items: List<ExpenseInput>,
        @McpToolParam(description = CONFIRM_HELP, required = false) confirmDuplicates: Boolean?,
    ): List<ExpenseResponse> {
        require(items.isNotEmpty() && items.size <= MAX_BATCH) { "Informe de 1 a $MAX_BATCH despesas." }
        val owner = ownership.resolve(profile)
        val details = items.mapIndexed { index, item ->
            runCatching { item.toValidRequest(validator).toDetails() }
                .getOrElse { throw IllegalArgumentException("Despesa ${index + 1}: ${it.message}", it) }
        }
        serializeLaunches(owner)
        if (confirmDuplicates != true) rejectDuplicates(owner, details)
        return responses.of(details.map { expenses.create(owner, it) })
    }

    @McpTool(
        name = "create_income",
        description = "Lança uma receita. Valor em centavos. Informe categoryId de uma categoria de receita.",
        annotations = McpTool.McpAnnotations(readOnlyHint = false, destructiveHint = false, idempotentHint = false),
    )
    @Transactional
    fun createIncome(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Descrição da receita") description: String?,
        @McpToolParam(description = "Valor em centavos") amountCents: Long?,
        @McpToolParam(description = "Data em que a receita entrou, AAAA-MM-DD") date: LocalDate?,
        @McpToolParam(description = "Categoria de receita", required = false) categoryId: java.util.UUID?,
        @McpToolParam(description = "true para receita fixa, que se repete todo mês", required = false)
        recurring: Boolean?,
        @McpToolParam(description = "Mês AAAA-MM do último lançamento da receita fixa; sem ele repete sem fim", required = false)
        recurringUntil: String?,
    ): IncomeResponse {
        val owner = ownership.resolve(profile)
        val until = recurringUntil?.let(::parseMonth)
        val request = IncomeRequest(description, amountCents, date, null, categoryId, recurring, recurringUntil = until)
        return IncomeResponse.from(incomes.create(owner, request.validated(validator).toDetails()), until.takeIf { recurring == true })
    }

    @McpTool(
        name = "get_account_balance",
        description = "Diz se o ponto de partida do \"Saldo livre\" já foi informado no perfil e lista as " +
            "receitas ainda não recebidas. Só o perfil COUPLE mostra o número.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional(readOnly = true)
    fun getAccountBalance(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
    ): AccountBalanceResponse = AccountBalanceResponse.from(accountBalances.state(ownership.resolve(profile)))

    @McpTool(
        name = "start_account_balance",
        description = "Informa o saldo da conta hoje, que é o ponto de partida do \"Saldo livre\". " +
            "receivedIncomeIds são as receitas com data futura que já caíram na conta e já estão no saldo. " +
            "Use get_account_balance para ver os ids. Só pergunte o saldo ao usuário, nunca invente.",
    )
    @Transactional
    fun startAccountBalance(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Saldo da conta hoje, em centavos") balanceCents: Long,
        @McpToolParam(description = "Ids das receitas futuras que já caíram", required = false)
        receivedIncomeIds: Set<java.util.UUID>?,
    ): AccountBalanceResponse =
        AccountBalanceResponse.from(
            accountBalances.start(ownership.resolve(profile), balanceCents, receivedIncomeIds.orEmpty()),
        )

    @McpTool(
        name = "mark_income_received",
        description = "Marca uma receita de data futura como \"Já caiu\" na conta. Só vale para receitas ainda " +
            "não chegadas na data.",
    )
    @Transactional
    fun markIncomeReceived(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Id da receita") id: java.util.UUID,
    ): IncomeResponse = IncomeResponse.from(incomes.markReceived(ownership.resolve(profile), id))

    @McpTool(
        name = "get_salary_days",
        description = "Dias do mês em que o salário cai (padrão 15 e 30), base do \"Saldo livre\", e sugestões " +
            "tiradas das receitas fixas da categoria Salário.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional(readOnly = true)
    fun getSalaryDays(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
    ): SalaryDaysResponse = SalaryDaysResponse.from(salaryDays.state(ownership.resolve(profile)))

    @McpTool(
        name = "set_salary_days",
        description = "Define os dias do mês em que o salário cai, de 1 a 4 dias entre 1 e 31. Dia maior que o mês " +
            "vale o último dia. O \"Saldo livre\" é recalculado na hora.",
    )
    @Transactional
    fun setSalaryDays(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Dias do mês, por exemplo [15, 30]") days: List<Int>,
    ): SalaryDaysResponse = SalaryDaysResponse.from(salaryDays.replace(ownership.resolve(profile), days))

    @McpTool(
        name = "get_monthly_summary",
        description = "Resumo do mês de um perfil: total, pago e pendente, por categoria e grupo 50/30/20, e próximas " +
            "parcelas. Todos os cálculos vêm da API do Spendly.",
        annotations = McpTool.McpAnnotations(readOnlyHint = true),
    )
    @Transactional
    fun getMonthlySummary(
        @McpToolParam(description = PROFILE_HELP) profile: Profile?,
        @McpToolParam(description = "Mês no formato AAAA-MM, por exemplo 2026-12") month: String,
    ): MonthlySummaryResponse {
        val owner = ownership.resolve(profile)
        val reference = parseMonth(month)
        generation.ensureGenerated(owner, reference)
        return MonthlySummaryResponse.from(summaries.summarize(owner, reference))
    }

    /** Duas chamadas iguais ao mesmo tempo esperam uma pela outra, e a segunda enxerga o lançamento da primeira. */
    private fun serializeLaunches(owner: Ownership) {
        jdbc.queryForList(
            "select pg_advisory_xact_lock(hashtextextended(?, 0))::text",
            String::class.java,
            "expense-launch:${owner.sharedAccountId ?: owner.userId}",
        )
    }

    private fun rejectDuplicates(owner: Ownership, details: List<ExpenseDetails>) {
        val repeated = details.withIndex().filter { (index, item) ->
            details.take(index).any { it.sameAs(item) } || expenseRepository.existsSimilar(
                owner, item.date, item.amountCents, item.paymentMethod, item.description,
            )
        }
        if (repeated.isNotEmpty()) {
            val list = repeated.joinToString("; ") { (index, item) ->
                "${index + 1} (${item.description}, ${item.amountCents} centavos, ${item.date})"
            }
            throw ApiException(
                ErrorCode.CONFLICT,
                "Possível duplicidade: $list já existe(m) ou se repete(m) neste pedido. Mostre ao usuário e, " +
                    "se ele confirmar que são compras diferentes, repita com confirmDuplicates=true.",
            )
        }
    }

    private fun ExpenseDetails.sameAs(other: ExpenseDetails) =
        date == other.date && amountCents == other.amountCents && paymentMethod == other.paymentMethod &&
            description.equals(other.description, ignoreCase = true)

    private companion object {
        const val CONFIRM_HELP = "true só depois de o usuário confirmar que a compra parecida já lançada é outra"
        const val EXPENSE_HELP = "Campos: description, amountCents (centavos), categoryId (de list_categories), " +
            "paymentMethod, date (AAAA-MM-DD, da compra), installmentCount (1 à vista), firstInstallmentNumber " +
            "(parcela atual, se em andamento), amountIsPerInstallment (true se amountCents é o valor de cada " +
            "parcela), cardId (só com CREDIT), note (observação livre, até 500 caracteres; vazia remove), " +
            "recurring (true para despesa fixa, que se repete todo mês; no cartão, cada mês cai na fatura certa), " +
            "paidBy (id de quem pagou, só no perfil COUPLE; vazio vale quem lança; os ids vêm de list_couple_members), " +
            "paid (só ao criar; ausente: Pix, débito, dinheiro e outros entram pagos, crédito e fixa ficam pendentes; " +
            "parcela com vencimento futuro fica pendente)."
    }
}

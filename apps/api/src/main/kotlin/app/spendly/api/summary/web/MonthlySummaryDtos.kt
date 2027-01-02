package app.spendly.api.summary.web

import app.spendly.api.balance.web.PendingIncomeResponse
import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.category.web.CategoryResponse
import app.spendly.api.summary.service.BudgetGroupShare
import app.spendly.api.summary.service.CategoryShare
import app.spendly.api.summary.service.ForecastPeriodKind
import app.spendly.api.summary.service.MonthlySummary
import app.spendly.api.summary.service.UpcomingInstallment
import io.swagger.v3.oas.annotations.media.Schema
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

private const val SHARE_DESCRIPTION = "Participação no total do mês em pontos-base (10000 = 100%); as participações da lista somam 10000"

@Schema(name = "MonthlySummary")
data class MonthlySummaryResponse(
    val month: YearMonth,
    val previousMonth: YearMonth,
    val nextMonth: YearMonth,
    @field:Schema(description = "Soma das parcelas que vencem no mês, em centavos") val totalCents: Long,
    @field:Schema(description = "Parte do total já marcada como paga, em centavos") val paidCents: Long,
    @field:Schema(description = "Parte do total ainda pendente, em centavos") val pendingCents: Long,
    @field:Schema(description = "Categorias com gasto no mês, da maior para a menor")
    val byCategory: List<CategoryShareResponse>,
    @field:Schema(description = "Os quatro grupos do 50/30/20, sempre presentes")
    val byBudgetGroup: List<BudgetGroupShareResponse>,
    @field:Schema(description = "Até 10 parcelas pendentes de compras parceladas que vencem depois do mês")
    val upcomingInstallments: List<UpcomingInstallmentResponse>,
    @field:Schema(description = "Quanto cada pessoa registrou no mês, da maior para a menor; cada despesa conta uma vez")
    val byRegistrant: List<RegistrantShareResponse>,
    @field:Schema(
        description = "Soma das receitas cujo mês de referência é o do resumo, em centavos; " +
            "nulo quando o controle de receitas está desligado",
        nullable = true,
    )
    val incomeCents: Long?,
    @field:Schema(
        description = "Transferências líquidas do mês para metas, em centavos: positivo é guardado, negativo é retirado. " +
            "Mexem no saldo, mas não são despesa nem receita",
    )
    val transfersCents: Long,
    @field:Schema(
        description = "Receitas do mês menos despesas e transferências para metas, em centavos, sem somar meses anteriores; " +
            "negativo quando as despesas passam das receitas; nulo quando o controle de receitas está desligado",
        nullable = true,
    )
    val availableBalanceCents: Long?,
    @field:Schema(
        description = "Teto de gastos do mês (necessidades mais desejos do 50/30/20 sobre as receitas do mês) " +
            "com saldo e percentual usado; nulo quando o mês não tem receitas",
        nullable = true,
    )
    val budget: BudgetStatusResponse?,
    @field:Schema(description = "Parcelas pendentes de compras parceladas que vencem no mês seguinte ao do resumo")
    val nextMonthInstallments: NextMonthInstallmentsResponse,
    @field:Schema(description = "Despesas fixas ativas previstas para o mês seguinte, pelo valor integral")
    val nextMonthRecurring: NextMonthRecurringResponse,
    @field:Schema(description = "Parcelas pendentes mais despesas fixas do mês seguinte, em centavos; é previsão, não saldo")
    val committedCents: Long,
    @field:Schema(description = "Previsão de fechamento do mês com o que já está lançado; compras novas ainda vão reduzir o saldo")
    val forecast: MonthEndForecastResponse,
    @field:Schema(
        description = "Quanto pode gastar até o próximo salário; só no perfil Casal, no mês corrente e depois de informado o saldo da conta",
        nullable = true,
    )
    val spendable: SpendableResponse?,
    @field:Schema(description = "Verdadeiro quando o Casal, no mês corrente, ainda não informou o saldo da conta")
    val spendableSetupPending: Boolean,
) {
    companion object {
        fun from(summary: MonthlySummary) = MonthlySummaryResponse(
            month = summary.month,
            previousMonth = summary.month.minusMonths(1),
            nextMonth = summary.month.plusMonths(1),
            totalCents = summary.totalCents,
            paidCents = summary.paidCents,
            pendingCents = summary.totalCents - summary.paidCents,
            byCategory = summary.byCategory.map {
                CategoryShareResponse(CategoryResponse.from(it.category), it.totalCents, it.shareBasisPoints)
            },
            byBudgetGroup = summary.byBudgetGroup.map {
                BudgetGroupShareResponse(it.group, it.totalCents, it.shareBasisPoints)
            },
            upcomingInstallments = summary.upcoming.map {
                UpcomingInstallmentResponse(
                    expenseId = it.expense.id,
                    description = it.expense.description,
                    category = CategoryResponse.from(it.category),
                    number = it.installment.number,
                    installmentCount = it.expense.installmentCount,
                    amountCents = it.installment.amountCents,
                    dueDate = it.installment.dueDate,
                )
            },
            byRegistrant = summary.byRegistrant.map {
                RegistrantShareResponse(it.userId, it.name, it.totalCents, it.shareBasisPoints)
            },
            incomeCents = summary.incomeCents,
            transfersCents = summary.transfersCents,
            availableBalanceCents = summary.availableBalanceCents,
            budget = summary.budget?.let {
                BudgetStatusResponse(it.amountCents, it.balanceCents, it.usedBasisPoints)
            },
            nextMonthInstallments = NextMonthInstallmentsResponse(
                totalCents = summary.nextMonthInstallments.totalCents,
                purchases = summary.nextMonthInstallments.purchases.map {
                    InstallmentPurchaseResponse(
                        expenseId = it.expense.id,
                        description = it.expense.description,
                        category = CategoryResponse.from(it.category),
                        amountCents = it.installment.amountCents,
                        dueDate = it.installment.dueDate,
                        nextNumber = it.installment.number,
                        installmentCount = it.expense.installmentCount,
                        paidCount = it.paidCount,
                        remainingCount = it.expense.installmentCount - it.installment.number,
                    )
                },
            ),
            nextMonthRecurring = NextMonthRecurringResponse(
                totalCents = summary.nextMonthRecurring.totalCents,
                items = summary.nextMonthRecurring.items.map {
                    RecurringCommitmentResponse(
                        id = it.expense.id,
                        description = it.expense.description,
                        category = CategoryResponse.from(it.category),
                        amountCents = it.expense.amountCents,
                        dueDate = it.dueDate,
                    )
                },
            ),
            committedCents = summary.committedCents,
            forecast = MonthEndForecastResponse(
                incomeCents = summary.forecast.incomeCents,
                transfersCents = summary.forecast.transfersCents,
                spentCents = summary.forecast.spentCents,
                upcomingInstallmentsCents = summary.forecast.upcomingInstallmentsCents,
                upcomingFixedCents = summary.forecast.upcomingFixedCents,
                balanceCents = summary.forecast.balanceCents,
                upcomingTotalCents = summary.forecast.upcomingTotalCents,
                dailyTotals = summary.forecast.dailyTotals.map { ForecastDayTotalResponse(it.date, it.totalCents) },
                shares = summary.forecast.shares.let {
                    ForecastSharesResponse(
                        spentBasisPoints = it.spentBasisPoints,
                        upcomingInstallmentsBasisPoints = it.upcomingInstallmentsBasisPoints,
                        upcomingFixedBasisPoints = it.upcomingFixedBasisPoints,
                        transfersBasisPoints = it.transfersBasisPoints,
                        balanceBasisPoints = it.balanceBasisPoints,
                    )
                },
                periods = summary.forecast.periods.map { ForecastPeriodResponse(it.kind, it.start, it.end, it.totalCents) },
                overdueCents = summary.forecast.overdueCents,
                upcoming = summary.forecast.upcoming.map {
                    ForecastItemResponse(
                        expenseId = it.expense.id,
                        description = it.expense.description,
                        category = CategoryResponse.from(it.category),
                        amountCents = it.installment.amountCents,
                        dueDate = it.installment.dueDate,
                        fixed = it.fixed,
                    )
                },
            ),
            spendable = summary.spendable?.let {
                SpendableResponse(
                    spendableCents = it.spendableCents,
                    accountBalanceCents = it.accountBalanceCents,
                    until = it.until,
                    payableCents = it.payableCents,
                    payables = it.payables.map { payable ->
                        PayableResponse(payable.expense.id, payable.expense.description, payable.amountCents, payable.dueDate)
                    },
                    savingsMissingCents = it.savingsMissingCents,
                    pendingReceipts = it.pendingReceipts.map(PendingIncomeResponse::from),
                )
            },
            spendableSetupPending = summary.spendableSetupPending,
        )
    }
}

@Schema(
    name = "Spendable",
    description = "Saldo da conta menos o que vence até o dia antes do próximo salário que ainda não caiu " +
        "e menos o que falta guardar no mês pelo plano de poupança",
)
data class SpendableResponse(
    @field:Schema(description = "Quanto pode gastar, em centavos; negativo quando falta dinheiro") val spendableCents: Long,
    @field:Schema(description = "Saldo da conta hoje, em centavos: ponto de partida mais receitas, menos pagamentos e metas") val accountBalanceCents: Long,
    @field:Schema(description = "Último dia considerado: o dia antes do próximo salário que ainda não caiu") val until: LocalDate,
    @field:Schema(description = "Soma do que vence até essa data e não foi pago, em centavos") val payableCents: Long,
    val payables: List<PayableResponse>,
    @field:Schema(description = "O que falta guardar no mês para cumprir o plano de poupança, sem contar rendimento, em centavos")
    val savingsMissingCents: Long,
    @field:Schema(description = "Receitas que vencem nos próximos dias e podem já ter caído")
    val pendingReceipts: List<PendingIncomeResponse>,
)

@Schema(name = "Payable")
data class PayableResponse(
    val expenseId: UUID,
    val description: String,
    @field:Schema(description = "Valor em centavos") val amountCents: Long,
    val dueDate: LocalDate,
)

@Schema(name = "CategoryShare")
data class CategoryShareResponse(
    val category: CategoryResponse,
    val totalCents: Long,
    @field:Schema(description = SHARE_DESCRIPTION) val shareBasisPoints: Int,
)

@Schema(name = "BudgetGroupShare")
data class BudgetGroupShareResponse(
    val budgetGroup: BudgetGroup,
    val totalCents: Long,
    @field:Schema(description = SHARE_DESCRIPTION) val shareBasisPoints: Int,
)

@Schema(name = "RegistrantShare")
data class RegistrantShareResponse(
    val userId: UUID,
    val name: String,
    val totalCents: Long,
    @field:Schema(description = SHARE_DESCRIPTION) val shareBasisPoints: Int,
)

@Schema(name = "UpcomingInstallment")
data class UpcomingInstallmentResponse(
    val expenseId: UUID,
    val description: String,
    val category: CategoryResponse,
    val number: Int,
    val installmentCount: Int,
    @field:Schema(description = "Valor da parcela em centavos") val amountCents: Long,
    val dueDate: LocalDate,
)

@Schema(name = "BudgetStatus", description = "Teto de gastos do mês: necessidades mais desejos do planejamento 50/30/20")
data class BudgetStatusResponse(
    @field:Schema(description = "Teto de gastos do mês em centavos") val amountCents: Long,
    @field:Schema(description = "Teto menos os gastos fora da poupança, em centavos; negativo quando estourou")
    val balanceCents: Long,
    @field:Schema(description = "Parte do teto usada em pontos-base (10000 = 100%); passa de 10000 se estourou")
    val usedBasisPoints: Long,
)

@Schema(name = "NextMonthInstallments")
data class NextMonthInstallmentsResponse(
    @field:Schema(description = "Soma das parcelas pendentes que vencem no mês seguinte, em centavos") val totalCents: Long,
    val purchases: List<InstallmentPurchaseResponse>,
)

@Schema(name = "InstallmentPurchase")
data class InstallmentPurchaseResponse(
    val expenseId: UUID,
    val description: String,
    val category: CategoryResponse,
    @field:Schema(description = "Valor da parcela que vence no mês seguinte, em centavos") val amountCents: Long,
    val dueDate: LocalDate,
    @field:Schema(description = "Número da parcela que vence no mês seguinte") val nextNumber: Int,
    val installmentCount: Int,
    @field:Schema(description = "Parcelas já pagas da compra") val paidCount: Int,
    @field:Schema(description = "Parcelas que restam depois da que vence no mês seguinte") val remainingCount: Int,
)

@Schema(name = "NextMonthRecurring")
data class NextMonthRecurringResponse(
    @field:Schema(description = "Soma das despesas fixas ativas previstas para o mês seguinte, em centavos") val totalCents: Long,
    val items: List<RecurringCommitmentResponse>,
)

@Schema(name = "RecurringCommitment")
data class RecurringCommitmentResponse(
    val id: UUID,
    val description: String,
    val category: CategoryResponse,
    @field:Schema(description = "Valor previsto, em centavos") val amountCents: Long,
    val dueDate: LocalDate,
)

@Schema(name = "MonthEndForecast")
data class MonthEndForecastResponse(
    @field:Schema(description = "Receitas do mês, em centavos") val incomeCents: Long,
    @field:Schema(description = "Transferências líquidas do mês para metas, em centavos") val transfersCents: Long,
    @field:Schema(description = "Parcelas do mês já pagas ou vencidas até hoje, em centavos") val spentCents: Long,
    @field:Schema(description = "Parcelas pendentes que ainda vencem no mês, exceto as de despesas fixas, em centavos")
    val upcomingInstallmentsCents: Long,
    @field:Schema(description = "Despesas fixas pendentes que ainda vencem no mês, em centavos") val upcomingFixedCents: Long,
    @field:Schema(description = "Saldo previsto no fim do mês: receitas menos gasto e o que ainda vence; negativo se faltar") val balanceCents: Long,
    @field:Schema(description = "Soma do que ainda vence no mês, em centavos") val upcomingTotalCents: Long,
    @field:Schema(description = "Total do que vence em cada dia, em ordem de data") val dailyTotals: List<ForecastDayTotalResponse>,
    val shares: ForecastSharesResponse,
    @field:Schema(description = "O que ainda vence no mês, em ordem de data") val upcoming: List<ForecastItemResponse>,
    @field:Schema(
        description = "O que ainda vence, cortado pelo primeiro dia de salário do mês (antes, no dia e depois); " +
            "períodos sem lançamento não aparecem. Se o salário já passou, um período só até o fim do mês",
    )
    val periods: List<ForecastPeriodResponse>,
    @field:Schema(description = "Parcelas deste mês vencidas antes de hoje e ainda não pagas, em centavos; zero em outros meses. " +
            "Já estão dentro de spentCents, então o saldo previsto não muda: é só informativo")
    val overdueCents: Long,
)

@Schema(name = "ForecastPeriod")
data class ForecastPeriodResponse(
    val kind: ForecastPeriodKind,
    val start: LocalDate,
    val end: LocalDate,
    @field:Schema(description = "Em centavos") val totalCents: Long,
)

@Schema(name = "ForecastDayTotal")
data class ForecastDayTotalResponse(val date: LocalDate, @field:Schema(description = "Em centavos") val totalCents: Long)

@Schema(
    name = "ForecastShares",
    description = "Participação de cada parte no total considerado (receita, ou a soma das partes se faltar dinheiro), em pontos-base somando 10000",
)
data class ForecastSharesResponse(
    val spentBasisPoints: Int,
    val upcomingInstallmentsBasisPoints: Int,
    val upcomingFixedBasisPoints: Int,
    @field:Schema(description = "Guardado em metas no mês; zero quando houve retirada líquida") val transfersBasisPoints: Int,
    @field:Schema(description = "Saldo previsto, ou o quanto falta se for negativo") val balanceBasisPoints: Int,
)

@Schema(name = "ForecastItem")
data class ForecastItemResponse(
    val expenseId: UUID,
    val description: String,
    val category: CategoryResponse,
    val amountCents: Long,
    val dueDate: LocalDate,
    @field:Schema(description = "Se vem de uma despesa fixa") val fixed: Boolean,
)

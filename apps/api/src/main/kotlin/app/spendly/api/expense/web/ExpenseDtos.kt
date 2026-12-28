package app.spendly.api.expense.web

import app.spendly.api.card.web.CardResponse
import app.spendly.api.category.web.CategoryResponse
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseDetails
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.expense.service.MonthlyExpense
import app.spendly.api.recurring.domain.RecurringScope
import app.spendly.api.sharedaccount.domain.Profile
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.Min
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Positive
import jakarta.validation.constraints.Size
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

private const val MAX_AMOUNT_CENTS = 100_000_000_000L
private const val MAX_INSTALLMENTS = 60L

enum class AmountType { TOTAL, INSTALLMENT }

data class ExpenseRequest(
    @field:NotBlank @field:Size(max = 120) val description: String?,
    @field:NotNull @field:Positive @field:Max(MAX_AMOUNT_CENTS)
    @field:Schema(description = "Valor em centavos; total da compra ou de cada parcela, conforme amountType", example = "12990")
    val amountCents: Long?,
    @field:NotNull val categoryId: UUID?,
    @field:NotNull val paymentMethod: PaymentMethod?,
    @field:NotNull @field:Schema(description = "Data da compra") val date: LocalDate?,
    @field:NotNull @field:Min(1) @field:Max(MAX_INSTALLMENTS)
    @field:Schema(
        description = "Número de parcelas; 1 é compra à vista. A 1ª vence na data da compra e as demais nos " +
            "meses seguintes; o resto da divisão em centavos fica na 1ª. Com firstInstallmentNumber maior " +
            "que 1, a data e o vencimento valem para a parcela atual.",
        example = "1",
    )
    val installmentCount: Int?,
    @field:Schema(
        description = "Despesa fixa: repete todo mês, sem parcelas. A API gera o lançamento de cada mês " +
            "e usa a fixa na previsão de compromissos do Resumo. Ausente: na criação equivale a falso e na " +
            "alteração mantém o estado atual.",
    )
    val recurring: Boolean? = null,
    @field:Schema(
        description = "Cartão de crédito da compra; só vale com paymentMethod CREDIT (INVALID_CARD). Numa despesa fixa, as " +
            "ocorrências dos meses seguintes usam o mesmo cartão. Com cartão, a 1ª parcela vence no vencimento da fatura em que a compra entra e as demais nos vencimentos " +
            "seguintes. Sem cartão, a 1ª vence na data da compra.",
    )
    val cardId: UUID? = null,
    @field:Schema(
        description = "Só na alteração de uma despesa fixa (com recurring verdadeiro): THIS muda apenas este " +
            "lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos " +
            "seguintes já gerados sem parcela paga. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING.",
    )
    val recurringScope: RecurringScope? = null,
    @field:Min(1) @field:Max(MAX_INSTALLMENTS)
    @field:Schema(
        description = "Número da parcela em que a compra está ao ser registrada; ausente equivale a 1. Só as " +
            "parcelas dessa em diante são lançadas (as anteriores já foram pagas fora do app) e a data informada " +
            "é a da parcela atual, não a da compra original. Não pode passar de installmentCount " +
            "(INVALID_INSTALLMENTS). O valor continua sendo o total da compra.",
        example = "4",
    )
    val firstInstallmentNumber: Int? = null,
    @field:Schema(
        description = "O que amountCents representa: TOTAL (padrão, valor da compra inteira) ou INSTALLMENT " +
            "(valor de cada parcela; a API guarda o total como parcela × installmentCount e as parcelas saem " +
            "todas iguais). O total não pode passar do limite do valor (VALIDATION_FAILED).",
        example = "INSTALLMENT",
    )
    val amountType: AmountType? = null,
    @field:Schema(
        description = "Só com recurring verdadeiro: mês (AAAA-MM) da última cobrança da despesa fixa; depois dele a " +
            "fixa não gera mais lançamentos nem entra na previsão. Ausente: sem fim. Na alteração com " +
            "THIS_AND_FOLLOWING, ausente remove o limite. Não pode ser anterior ao mês da data (VALIDATION_FAILED).",
        example = "2027-12",
        type = "string",
        pattern = "^\\d{4}-\\d{2}$",
    )
    val recurringUntil: YearMonth? = null,
    @field:Schema(
        description = "Quem pagou a despesa, para o acerto de contas do casal. Só vale no perfil Casal e precisa ser " +
            "um dos dois integrantes (INVALID_PAYER). Ausente: na criação é quem registra e na alteração mantém o atual.",
    )
    val paidBy: UUID? = null,
    @field:Size(max = 500)
    @field:Schema(
        description = "Observação livre sobre a despesa. Ausente mantém a observação atual; vazia remove. Numa despesa fixa, " +
            "vale para os lançamentos dos meses seguintes.",
    )
    val note: String? = null,
    @field:Schema(
        description = "Só na criação: se a despesa já foi paga. Ausente: entra paga com Pix, débito, dinheiro ou outros " +
            "e fica pendente no crédito e em despesa fixa. Parcelas com vencimento futuro ficam pendentes. " +
            "No crédito, verdadeiro dá VALIDATION_FAILED, porque quem paga é a fatura. Ignorado na alteração.",
    )
    val paid: Boolean? = null,
) {
    fun toDetails() = ExpenseDetails(
        description!!.trim(),
        totalCents(),
        categoryId!!,
        paymentMethod!!,
        date!!,
        installmentCount!!,
        recurring,
        cardId,
        recurringScope,
        firstInstallmentNumber ?: 1,
        recurringUntil,
        paidBy,
        note?.trim(),
        paid,
    )

    private fun totalCents(): Long {
        if (amountType != AmountType.INSTALLMENT) return amountCents!!
        val total = amountCents!! * installmentCount!!
        if (total > MAX_AMOUNT_CENTS) throw ApiException(ErrorCode.VALIDATION_FAILED)
        return total
    }
}

data class MoveExpenseRequest(
    @field:NotNull @field:Schema(description = "Perfil de destino; precisa ser diferente do perfil ativo")
    val targetProfile: Profile?,
    @field:Schema(
        description = "Categoria de despesa do perfil de destino. Ausente: usa a de mesmo nome no destino e, se " +
            "não houver, cria uma igual (nome, cor, ícone e grupo 50/30/20).",
    )
    val categoryId: UUID? = null,
    @field:Schema(
        description = "Cartão do perfil de destino. Ausente: usa o de mesmo nome no destino; sem correspondente, " +
            "a despesa fica sem cartão e as parcelas passam a vencer na data da compra.",
    )
    val cardId: UUID? = null,
)

@Schema(name = "ExpenseAuthor", description = "Quem registrou a despesa")
data class ExpenseAuthorResponse(val id: UUID, val name: String)

@Schema(name = "Expense")
data class ExpenseResponse(
    val id: UUID,
    val description: String,
    @field:Schema(description = "Observação livre; ausente quando não há") val note: String?,
    @field:Schema(description = "Valor total da compra em centavos") val amountCents: Long,
    val category: CategoryResponse,
    val paymentMethod: PaymentMethod,
    @field:Schema(description = "Cartão da compra, quando informado") val card: CardResponse?,
    val date: LocalDate,
    val installmentCount: Int,
    @field:Schema(description = "Número da primeira parcela lançada; maior que 1 quando a compra entrou já em andamento")
    val firstInstallmentNumber: Int,
    @field:Schema(description = "Despesa fixa, que se repete todo mês") val recurring: Boolean,
    @field:Schema(description = "Mês (AAAA-MM) da última cobrança da despesa fixa; ausente quando não tem fim", type = "string", example = "2027-12")
    val recurringUntil: YearMonth?,
    val registeredBy: ExpenseAuthorResponse,
    @field:Schema(description = "Quem pagou a despesa; é quem registrou, salvo no Casal quando outro integrante pagou")
    val paidBy: ExpenseAuthorResponse,
    val createdAt: Instant,
    @field:Schema(description = "Parcelas em ordem; compra à vista tem uma só") val installments: List<InstallmentResponse>,
)

@Schema(name = "Installment")
data class InstallmentResponse(
    val number: Int,
    @field:Schema(description = "Valor da parcela em centavos") val amountCents: Long,
    @field:Schema(description = "Vencimento; o mês da parcela é o desta data") val dueDate: LocalDate,
    val paid: Boolean,
) {
    companion object {
        fun from(installment: ExpenseInstallment) =
            InstallmentResponse(installment.number, installment.amountCents, installment.dueDate, installment.isPaid)
    }
}

@Schema(name = "MonthlyExpense", description = "Despesa com a parcela que vence no mês consultado")
data class MonthlyExpenseResponse(val expense: ExpenseResponse, val installment: InstallmentResponse)

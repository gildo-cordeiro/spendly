package app.spendly.api.card.web

import app.spendly.api.card.domain.Card
import app.spendly.api.card.domain.CardBrand
import app.spendly.api.card.domain.CardDetails
import app.spendly.api.card.service.CardInvoice
import app.spendly.api.card.service.CardInvoiceDetail
import app.spendly.api.card.service.InvoiceStatus
import app.spendly.api.expense.repository.CardPurchase
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.Min
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Pattern
import jakarta.validation.constraints.Size
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

private const val COLOR_PATTERN = "^#[0-9A-Fa-f]{6}$"
private const val LAST_DIGITS_PATTERN = "^[0-9]{4}$"
private const val CLOSING_DESCRIPTION =
    "Dia do mês em que a fatura fecha. Compras a partir desse dia entram na fatura seguinte; em meses " +
        "mais curtos vale o último dia."
private const val DUE_DESCRIPTION =
    "Dia do mês em que a fatura vence. Se for maior que o dia de fechamento, vence no mês do fechamento; " +
        "senão, no mês seguinte."

data class CardRequest(
    @field:NotBlank @field:Size(max = 50) val name: String?,
    @field:NotNull val brand: CardBrand?,
    @field:Pattern(regexp = LAST_DIGITS_PATTERN, message = "deve ter 4 dígitos")
    @field:Schema(description = "Últimos 4 dígitos do cartão; nunca envie o número completo", example = "1234")
    val lastDigits: String?,
    @field:NotNull @field:Pattern(regexp = COLOR_PATTERN, message = "deve ser uma cor no formato #RRGGBB")
    @field:Schema(example = "#5275D8")
    val color: String?,
    @field:NotNull @field:Min(1) @field:Max(31) @field:Schema(description = CLOSING_DESCRIPTION, example = "25")
    val closingDay: Int?,
    @field:NotNull @field:Min(1) @field:Max(31) @field:Schema(description = DUE_DESCRIPTION, example = "5")
    val dueDay: Int?,
) {
    fun toDetails() = CardDetails(name!!.trim(), brand!!, lastDigits, color!!.uppercase(), closingDay!!, dueDay!!)
}

@Schema(name = "Card")
data class CardResponse(
    val id: UUID,
    val name: String,
    val brand: CardBrand,
    val lastDigits: String?,
    @field:Schema(example = "#5275D8") val color: String,
    @field:Schema(description = CLOSING_DESCRIPTION) val closingDay: Int,
    @field:Schema(description = DUE_DESCRIPTION) val dueDay: Int,
    val archived: Boolean,
) {
    companion object {
        fun from(card: Card) = CardResponse(
            card.id,
            card.name,
            card.brand,
            card.lastDigits,
            card.color,
            card.closingDay,
            card.dueDay,
            card.isArchived,
        )
    }
}

@Schema(name = "CardInvoice")
data class CardInvoiceResponse(
    val cardId: UUID,
    @field:Schema(type = "string", example = "2026-12", description = "Mês de vencimento da fatura (AAAA-MM)")
    val month: YearMonth,
    @field:Schema(description = "Quantidade de parcelas da fatura que mudaram de situação")
    val installmentCount: Int,
)

@Schema(name = "CardInvoiceSummary")
data class CardInvoiceSummaryResponse(
    val cardId: UUID,
    @field:Schema(type = "string", example = "2026-12", description = "Mês de vencimento da fatura (AAAA-MM)")
    val month: YearMonth,
    val dueDate: LocalDate,
    @field:Schema(description = "Soma das parcelas da fatura, em centavos")
    val amountCents: Long,
    @field:Schema(description = "Verdadeiro quando todas as parcelas da fatura estão pagas")
    val paid: Boolean,
) {
    companion object {
        fun from(invoice: CardInvoice) =
            CardInvoiceSummaryResponse(invoice.cardId, invoice.month, invoice.dueDate, invoice.amountCents, invoice.paid)
    }
}

@Schema(name = "CardInvoicePurchase")
data class CardInvoicePurchaseResponse(
    val expenseId: UUID,
    val description: String,
    @field:Schema(description = "Data da compra")
    val date: LocalDate,
    @field:Schema(description = "Momento em que a compra foi lançada no Spendly")
    val registeredAt: Instant,
    @field:Schema(description = "Número da parcela que cai nesta fatura")
    val installmentNumber: Int,
    val installmentCount: Int,
    @field:Schema(description = "Valor da parcela nesta fatura, em centavos")
    val amountCents: Long,
    val paid: Boolean,
) {
    companion object {
        fun from(purchase: CardPurchase) = CardInvoicePurchaseResponse(
            purchase.expenseId,
            purchase.description,
            purchase.date,
            purchase.registeredAt,
            purchase.installmentNumber,
            purchase.installmentCount,
            purchase.amountCents,
            purchase.paidAt != null,
        )
    }
}

@Schema(name = "CardInvoiceDetail")
data class CardInvoiceDetailResponse(
    val cardId: UUID,
    @field:Schema(type = "string", example = "2026-12", description = "Mês de vencimento da fatura (AAAA-MM)")
    val month: YearMonth,
    @field:Schema(description = "Dia em que a fatura fecha; compras a partir dele entram na fatura seguinte")
    val closingDate: LocalDate,
    val dueDate: LocalDate,
    @field:Schema(description = "Soma das parcelas da fatura, em centavos")
    val amountCents: Long,
    @field:Schema(description = "OPEN antes do fechamento, CLOSED depois dele, PAID quando todas as parcelas estão pagas")
    val status: InvoiceStatus,
    @field:Schema(description = "Compras da fatura, da lançada por último para a lançada primeiro")
    val purchases: List<CardInvoicePurchaseResponse>,
) {
    companion object {
        fun from(invoice: CardInvoiceDetail) = CardInvoiceDetailResponse(
            invoice.cardId,
            invoice.month,
            invoice.closingDate,
            invoice.dueDate,
            invoice.amountCents,
            invoice.status,
            invoice.purchases.map(CardInvoicePurchaseResponse::from),
        )
    }
}

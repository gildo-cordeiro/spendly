package app.spendly.api.installment.web

import app.spendly.api.card.web.CardResponse
import app.spendly.api.category.web.CategoryResponse
import app.spendly.api.installment.service.InstallmentSchedule
import app.spendly.api.installment.service.ScheduleCardTotal
import app.spendly.api.installment.service.ScheduleItem
import app.spendly.api.installment.service.ScheduleMonth
import app.spendly.api.installment.service.SchedulePurchase
import io.swagger.v3.oas.annotations.media.Schema
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

@Schema(name = "InstallmentSchedule")
data class InstallmentScheduleResponse(
    val from: YearMonth,
    @field:Schema(description = "Cartões das compras do período, por nome; compras sem cartão não têm entrada aqui")
    val cards: List<CardResponse>,
    @field:Schema(description = "Um item por mês do período, inclusive os sem parcelas, em ordem")
    val months: List<ScheduleMonthResponse>,
    @field:Schema(description = "Compras parceladas com parcela pendente a partir do mês inicial, da que acaba antes para a que acaba depois")
    val purchases: List<SchedulePurchaseResponse>,
) {
    companion object {
        fun from(schedule: InstallmentSchedule) = InstallmentScheduleResponse(
            from = schedule.from,
            cards = schedule.cards.map(CardResponse::from),
            months = schedule.months.map(ScheduleMonthResponse::from),
            purchases = schedule.purchases.map(SchedulePurchaseResponse::from),
        )
    }
}

@Schema(name = "ScheduleMonth")
data class ScheduleMonthResponse(
    val month: YearMonth,
    @field:Schema(description = "Soma das parcelas de compras parceladas que vencem no mês, em centavos")
    val totalCents: Long,
    @field:Schema(description = "Parte do total ainda não paga, em centavos") val pendingCents: Long,
    @field:Schema(description = "Soma das últimas parcelas do mês, em centavos; é o que deixa de vencer no mês seguinte")
    val endingCents: Long,
    @field:Schema(description = "Quantidade de compras cuja última parcela vence no mês") val endingCount: Int,
    @field:Schema(description = "Totais do mês por cartão; cardId nulo agrupa as compras sem cartão")
    val byCard: List<ScheduleCardTotalResponse>,
    @field:Schema(description = "Parcelas do mês, da maior para a menor") val items: List<ScheduleItemResponse>,
) {
    companion object {
        fun from(month: ScheduleMonth) = ScheduleMonthResponse(
            month = month.month,
            totalCents = month.totalCents,
            pendingCents = month.pendingCents,
            endingCents = month.endingCents,
            endingCount = month.endingCount,
            byCard = month.byCard.map(ScheduleCardTotalResponse::from),
            items = month.items.map(ScheduleItemResponse::from),
        )
    }
}

@Schema(name = "ScheduleCardTotal")
data class ScheduleCardTotalResponse(
    val cardId: UUID?,
    val totalCents: Long,
    val pendingCents: Long,
    val endingCents: Long,
    val endingCount: Int,
) {
    companion object {
        fun from(total: ScheduleCardTotal) = ScheduleCardTotalResponse(
            cardId = total.cardId,
            totalCents = total.totalCents,
            pendingCents = total.pendingCents,
            endingCents = total.endingCents,
            endingCount = total.endingCount,
        )
    }
}

@Schema(name = "ScheduleItem")
data class ScheduleItemResponse(
    val expenseId: UUID,
    val description: String,
    val category: CategoryResponse,
    @field:Schema(description = "Cartão da compra; nulo quando não há") val cardId: UUID?,
    val number: Int,
    val installmentCount: Int,
    val amountCents: Long,
    val dueDate: LocalDate,
    val paid: Boolean,
    @field:Schema(description = "Verdadeiro quando é a última parcela da compra") val last: Boolean,
) {
    companion object {
        fun from(item: ScheduleItem) = ScheduleItemResponse(
            expenseId = item.expense.id,
            description = item.expense.description,
            category = CategoryResponse.from(item.category),
            cardId = item.expense.cardId,
            number = item.installment.number,
            installmentCount = item.expense.installmentCount,
            amountCents = item.installment.amountCents,
            dueDate = item.installment.dueDate,
            paid = item.installment.isPaid,
            last = item.last,
        )
    }
}

@Schema(name = "SchedulePurchase")
data class SchedulePurchaseResponse(
    val expenseId: UUID,
    val description: String,
    val category: CategoryResponse,
    @field:Schema(description = "Cartão da compra; nulo quando não há") val cardId: UUID?,
    val installmentCount: Int,
    @field:Schema(description = "Parcelas já pagas, contando as anteriores à primeira lançada") val paidCount: Int,
    @field:Schema(description = "Número da próxima parcela pendente") val nextNumber: Int,
    @field:Schema(description = "Valor da próxima parcela pendente, em centavos") val installmentCents: Long,
    @field:Schema(description = "Vencimento da próxima parcela pendente") val nextDueDate: LocalDate,
    @field:Schema(description = "Soma das parcelas ainda pendentes, em centavos") val remainingCents: Long,
    @field:Schema(description = "Vencimento da última parcela") val lastDueDate: LocalDate,
) {
    companion object {
        fun from(purchase: SchedulePurchase) = SchedulePurchaseResponse(
            expenseId = purchase.expense.id,
            description = purchase.expense.description,
            category = CategoryResponse.from(purchase.category),
            cardId = purchase.expense.cardId,
            installmentCount = purchase.expense.installmentCount,
            paidCount = purchase.paidCount,
            nextNumber = purchase.nextInstallment.number,
            installmentCents = purchase.nextInstallment.amountCents,
            nextDueDate = purchase.nextInstallment.dueDate,
            remainingCents = purchase.remainingCents,
            lastDueDate = purchase.lastDueDate,
        )
    }
}

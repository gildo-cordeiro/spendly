package app.spendly.api.history.web

import app.spendly.api.category.web.CategoryResponse
import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.history.service.MonthDistribution
import app.spendly.api.history.service.MonthPoint
import app.spendly.api.history.service.PaymentMethodShare
import app.spendly.api.summary.web.CategoryShareResponse
import io.swagger.v3.oas.annotations.media.Schema
import java.time.YearMonth

@Schema(name = "MonthPoint")
data class MonthPointResponse(
    val month: YearMonth,
    @field:Schema(description = "Soma das parcelas que vencem no mês, em centavos") val expensesCents: Long,
    @field:Schema(description = "Parte das despesas do mês já marcada como paga, em centavos") val paidCents: Long,
    @field:Schema(
        description = "Receitas com mês de referência igual ao mês, em centavos; nulo com o controle de receitas desligado",
        nullable = true,
    )
    val incomeCents: Long?,
    @field:Schema(description = "Guardado nas metas menos retirado delas no mês, em centavos; negativo quando saiu mais do que entrou")
    val goalTransfersCents: Long,
    @field:Schema(
        description = "Receitas menos despesas e menos o guardado nas metas do mês, em centavos; nulo com o controle desligado",
        nullable = true,
    )
    val balanceCents: Long?,
) {
    companion object {
        fun from(point: MonthPoint) = MonthPointResponse(
            point.month,
            point.expensesCents,
            point.paidCents,
            point.incomeCents,
            point.goalTransfersCents,
            point.balanceCents,
        )
    }
}

@Schema(name = "PaymentMethodShare")
data class PaymentMethodShareResponse(
    val paymentMethod: PaymentMethod,
    val totalCents: Long,
    @field:Schema(description = "Participação no total do mês em pontos-base (10000 = 100%); a lista soma 10000")
    val shareBasisPoints: Int,
) {
    companion object {
        fun from(share: PaymentMethodShare) =
            PaymentMethodShareResponse(share.paymentMethod, share.totalCents, share.shareBasisPoints)
    }
}

@Schema(name = "MonthDistribution")
data class MonthDistributionResponse(
    val month: YearMonth,
    @field:Schema(description = "Soma das parcelas que vencem no mês, em centavos") val totalCents: Long,
    @field:Schema(description = "As cinco formas de pagamento, sempre presentes")
    val byPaymentMethod: List<PaymentMethodShareResponse>,
    @field:Schema(description = "Categorias com gasto no mês, da maior para a menor")
    val byCategory: List<CategoryShareResponse>,
) {
    companion object {
        fun from(distribution: MonthDistribution) = MonthDistributionResponse(
            distribution.month,
            distribution.totalCents,
            distribution.byPaymentMethod.map(PaymentMethodShareResponse::from),
            distribution.byCategory.map {
                CategoryShareResponse(CategoryResponse.from(it.category), it.totalCents, it.shareBasisPoints)
            },
        )
    }
}

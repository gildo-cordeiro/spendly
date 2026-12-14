package app.spendly.api.expense

import app.spendly.api.category.CategoryResponse
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.Min
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Positive
import jakarta.validation.constraints.Size
import java.time.Instant
import java.time.LocalDate
import java.util.UUID

private const val MAX_AMOUNT_CENTS = 100_000_000_000L
private const val MAX_INSTALLMENTS = 60L

data class ExpenseRequest(
    @field:NotBlank @field:Size(max = 120) val description: String?,
    @field:NotNull @field:Positive @field:Max(MAX_AMOUNT_CENTS)
    @field:Schema(description = "Valor total da compra em centavos", example = "12990")
    val amountCents: Long?,
    @field:NotNull val categoryId: UUID?,
    @field:NotNull val paymentMethod: PaymentMethod?,
    @field:NotNull @field:Schema(description = "Data da compra") val date: LocalDate?,
    @field:NotNull @field:Min(1) @field:Max(MAX_INSTALLMENTS)
    @field:Schema(description = "Número de parcelas; 1 é compra à vista", example = "1")
    val installmentCount: Int?,
    @field:NotNull val scope: ExpenseScope?,
) {
    fun toDetails() = ExpenseDetails(
        description!!.trim(),
        amountCents!!,
        categoryId!!,
        paymentMethod!!,
        date!!,
        installmentCount!!,
        scope!!,
    )
}

@Schema(name = "ExpenseAuthor", description = "Quem registrou a despesa")
data class ExpenseAuthorResponse(val id: UUID, val name: String)

@Schema(name = "Expense")
data class ExpenseResponse(
    val id: UUID,
    val description: String,
    @field:Schema(description = "Valor total da compra em centavos") val amountCents: Long,
    val category: CategoryResponse,
    val paymentMethod: PaymentMethod,
    val date: LocalDate,
    val installmentCount: Int,
    val scope: ExpenseScope,
    val registeredBy: ExpenseAuthorResponse,
    val createdAt: Instant,
)

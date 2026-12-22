package app.spendly.api.mcp

import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.expense.web.AmountType
import app.spendly.api.expense.web.ExpenseRequest
import java.time.LocalDate
import java.util.UUID

data class ExpenseInput(
    val description: String?,
    val amountCents: Long?,
    val categoryId: UUID?,
    val paymentMethod: PaymentMethod?,
    val date: LocalDate?,
    val installmentCount: Int? = null,
    val firstInstallmentNumber: Int? = null,
    val amountIsPerInstallment: Boolean? = null,
    val cardId: UUID? = null,
) {
    fun toRequest() = ExpenseRequest(
        description = description,
        amountCents = amountCents,
        categoryId = categoryId,
        paymentMethod = paymentMethod,
        date = date,
        installmentCount = installmentCount ?: 1,
        cardId = cardId,
        firstInstallmentNumber = firstInstallmentNumber,
        amountType = if (amountIsPerInstallment == true) AmountType.INSTALLMENT else AmountType.TOTAL,
    )
}

package app.spendly.api.mcp

import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.expense.web.AmountType
import app.spendly.api.expense.web.ExpenseRequest
import app.spendly.api.recurring.domain.RecurringScope
import java.time.LocalDate
import java.time.YearMonth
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
    val recurring: Boolean? = null,
    val recurringScope: RecurringScope? = null,
    val recurringUntil: YearMonth? = null,
    val paidBy: UUID? = null,
    val note: String? = null,
    val paid: Boolean? = null,
) {
    fun toRequest() = ExpenseRequest(
        description = description,
        amountCents = amountCents,
        categoryId = categoryId,
        paymentMethod = paymentMethod,
        date = date,
        installmentCount = installmentCount ?: 1,
        cardId = cardId,
        recurring = recurring,
        recurringScope = recurringScope,
        recurringUntil = recurringUntil,
        note = note,
        firstInstallmentNumber = firstInstallmentNumber,
        paidBy = paidBy,
        paid = paid,
        amountType = if (amountIsPerInstallment == true) AmountType.INSTALLMENT else AmountType.TOTAL,
    )
}

internal const val MONTH_HELP = "Mês no formato AAAA-MM, por exemplo 2026-12"

internal fun parseMonth(raw: String): java.time.YearMonth =
    runCatching { java.time.YearMonth.parse(raw.trim()) }.getOrElse {
        throw app.spendly.api.error.ApiException(
            app.spendly.api.error.ErrorCode.VALIDATION_FAILED,
            "Mês inválido: use AAAA-MM, por exemplo 2026-12.",
        )
    }

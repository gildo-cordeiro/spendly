package app.spendly.api.card.domain

import java.time.LocalDate
import java.time.YearMonth

object InvoiceCalendar {

    fun firstDueDate(purchase: LocalDate, closingDay: Int, dueDay: Int): LocalDate {
        val purchaseMonth = YearMonth.from(purchase)
        val closing = purchaseMonth.atDay(minOf(closingDay, purchaseMonth.lengthOfMonth()))
        val closingMonth = if (purchase.isBefore(closing)) purchaseMonth else purchaseMonth.plusMonths(1)
        val dueMonth = if (dueDay > closingDay) closingMonth else closingMonth.plusMonths(1)
        return dueMonth.atDay(minOf(dueDay, dueMonth.lengthOfMonth()))
    }
}

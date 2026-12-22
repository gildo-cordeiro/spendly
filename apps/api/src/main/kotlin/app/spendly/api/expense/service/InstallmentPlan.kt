package app.spendly.api.expense.service

import app.spendly.api.card.domain.Card
import app.spendly.api.card.domain.InvoiceCalendar
import java.time.LocalDate
import java.time.YearMonth

data class PlannedInstallment(val number: Int, val amountCents: Long, val dueDate: LocalDate)

object InstallmentPlan {

    fun of(totalCents: Long, count: Int, firstDueDate: LocalDate, dueDay: Int? = null): List<PlannedInstallment> {
        require(count >= 1) { "count must be at least 1" }
        require(totalCents >= count) { "total must cover one cent per installment" }
        val base = totalCents / count
        val remainder = totalCents % count
        return (1..count).map { number ->
            PlannedInstallment(
                number = number,
                amountCents = if (number == 1) base + remainder else base,
                dueDate = dueDateOf(firstDueDate, dueDay, number),
            )
        }
    }

    fun forPurchase(totalCents: Long, count: Int, purchaseDate: LocalDate, card: Card?): List<PlannedInstallment> =
        if (card == null) {
            of(totalCents, count, purchaseDate)
        } else {
            of(
                totalCents,
                count,
                InvoiceCalendar.firstDueDate(purchaseDate, card.closingDay, card.dueDay),
                card.dueDay,
            )
        }

    private fun dueDateOf(firstDueDate: LocalDate, dueDay: Int?, number: Int): LocalDate {
        if (dueDay == null) return firstDueDate.plusMonths(number - 1L)
        val month = YearMonth.from(firstDueDate).plusMonths(number - 1L)
        return month.atDay(minOf(dueDay, month.lengthOfMonth()))
    }
}

package app.spendly.api.expense.service

import java.time.LocalDate

data class PlannedInstallment(val number: Int, val amountCents: Long, val dueDate: LocalDate)

object InstallmentPlan {

    fun of(totalCents: Long, count: Int, firstDueDate: LocalDate): List<PlannedInstallment> {
        require(count >= 1) { "count must be at least 1" }
        require(totalCents >= count) { "total must cover one cent per installment" }
        val base = totalCents / count
        val remainder = totalCents % count
        return (1..count).map { number ->
            PlannedInstallment(
                number = number,
                amountCents = if (number == 1) base + remainder else base,
                dueDate = firstDueDate.plusMonths(number - 1L),
            )
        }
    }
}

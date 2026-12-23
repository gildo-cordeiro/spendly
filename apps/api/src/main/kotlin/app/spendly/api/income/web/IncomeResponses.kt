package app.spendly.api.income.web

import app.spendly.api.income.domain.Income
import app.spendly.api.recurring.repository.RecurringIncomeRepository
import java.time.YearMonth
import org.springframework.stereotype.Component

@Component
internal class IncomeResponses(private val recurring: RecurringIncomeRepository) {

    fun of(income: Income): IncomeResponse = of(listOf(income)).single()

    fun of(incomes: List<Income>): List<IncomeResponse> {
        if (incomes.isEmpty()) return emptyList()
        val endMonths = recurring.findAllById(incomes.mapNotNull { it.recurringIncomeId }.toSet())
            .associate { it.id to it.endMonth?.let(YearMonth::from) }
        return incomes.map { IncomeResponse.from(it, it.recurringIncomeId?.let(endMonths::get)) }
    }
}

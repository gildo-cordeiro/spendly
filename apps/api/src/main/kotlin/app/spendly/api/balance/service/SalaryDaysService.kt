package app.spendly.api.balance.service

import app.spendly.api.balance.domain.SalaryDays
import app.spendly.api.balance.repository.SalaryDaysRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.recurring.repository.RecurringIncomeRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.LocalDate
import java.time.YearMonth
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

val DEFAULT_SALARY_DAYS = listOf(15, 30)
private const val MAX_SALARY_DAYS = 4

data class SalarySuggestion(val description: String, val amountCents: Long, val day: Int, val used: Boolean)

data class SalaryDaysState(val days: List<Int>, val suggestions: List<SalarySuggestion>)

@Service
class SalaryDaysService(
    private val salaryDays: SalaryDaysRepository,
    private val recurringIncomes: RecurringIncomeRepository,
) {

    @Transactional(readOnly = true)
    fun days(owner: Ownership): List<Int> = salaryDays.findOf(owner)?.days ?: DEFAULT_SALARY_DAYS

    @Transactional(readOnly = true)
    fun state(owner: Ownership): SalaryDaysState {
        val current = days(owner)
        val suggestions = recurringIncomes.findActiveSalaries(owner).map {
            SalarySuggestion(it.description, it.amountCents, it.dayOfMonth, it.dayOfMonth in current)
        }.sortedBy { it.day }
        return SalaryDaysState(current, suggestions)
    }

    @Transactional
    fun replace(owner: Ownership, days: List<Int>): SalaryDaysState {
        val normalized = days.distinct().sorted()
        if (normalized.isEmpty() || normalized.size > MAX_SALARY_DAYS || normalized.any { it !in 1..31 }) {
            throw ApiException(ErrorCode.VALIDATION_FAILED)
        }
        val existing = salaryDays.findOf(owner)
        if (existing == null) {
            salaryDays.saveAndFlush(SalaryDays(owner.userId, owner.sharedAccountId, normalized))
        } else {
            existing.replace(normalized)
        }
        return state(owner)
    }

    companion object {
        fun paydayAfter(days: List<Int>, date: LocalDate): LocalDate =
            listOf(YearMonth.from(date), YearMonth.from(date).plusMonths(1))
                .flatMap { month -> days.map { month.atDay(minOf(it, month.lengthOfMonth())) } }
                .first { it.isAfter(date) }
    }
}

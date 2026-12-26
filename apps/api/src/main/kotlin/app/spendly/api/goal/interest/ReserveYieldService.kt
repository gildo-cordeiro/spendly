package app.spendly.api.goal.interest

import app.spendly.api.config.UserTimeZone
import app.spendly.api.goal.domain.Goal
import app.spendly.api.goal.domain.GoalContribution
import java.time.LocalDate
import org.springframework.stereotype.Service

@Service
class ReserveYieldService(private val rates: CdiRateService) {

    fun estimate(goal: Goal, contributions: List<GoalContribution>): YieldEstimate? {
        if (!goal.emergencyReserve || contributions.isEmpty()) return null
        val ordered = contributions.sortedWith(compareBy({ it.date }, { it.createdAt }))
        val today = LocalDate.now(UserTimeZone.zone)
        val movements = ordered.map { Movement(it.date, it.amountCents, it.kind) }
        return ReserveYieldCalculator.estimate(
            movements,
            goal.cdiPercent,
            rates.ratesBetween(ordered.first().date, today),
            today,
        )
    }

    /** Estimativa até o fim do mês, ou [MonthEndEstimate.ready] falso se o CDI ainda não cobre o fim do mês. */
    fun estimateUntil(goal: Goal, contributions: List<GoalContribution>, monthEnd: LocalDate): MonthEndEstimate {
        val ordered = contributions.filter { !it.date.isAfter(monthEnd) }
            .sortedWith(compareBy({ it.date }, { it.createdAt }))
        if (ordered.isEmpty()) return MonthEndEstimate(ready = true, estimate = null)
        val monthRates = rates.ratesBetween(ordered.first().date, monthEnd)
        if (monthRates.isEmpty() || monthRates.lastKey().isBefore(monthEnd.minusDays(RATE_LAG_DAYS))) {
            return MonthEndEstimate(ready = false, estimate = null)
        }
        val movements = ordered.map { Movement(it.date, it.amountCents, it.kind) }
        return MonthEndEstimate(
            ready = true,
            estimate = ReserveYieldCalculator.estimate(movements, goal.cdiPercent, monthRates, monthEnd.plusDays(1)),
        )
    }

    private companion object {
        const val RATE_LAG_DAYS = 4L
    }
}

data class MonthEndEstimate(val ready: Boolean, val estimate: YieldEstimate?)

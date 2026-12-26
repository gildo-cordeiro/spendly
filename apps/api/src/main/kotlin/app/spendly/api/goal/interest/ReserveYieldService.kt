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
}

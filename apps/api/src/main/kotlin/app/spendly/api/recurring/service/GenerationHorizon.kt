package app.spendly.api.recurring.service

import app.spendly.api.config.UserTimeZone
import java.time.YearMonth

internal object GenerationHorizon {
    private const val MAX_MONTHS_AHEAD = 120L

    fun target(through: YearMonth?): YearMonth {
        val current = YearMonth.now(UserTimeZone.zone)
        val limit = current.plusMonths(MAX_MONTHS_AHEAD)
        return when {
            through == null || through <= current -> current
            through > limit -> limit
            else -> through
        }
    }
}

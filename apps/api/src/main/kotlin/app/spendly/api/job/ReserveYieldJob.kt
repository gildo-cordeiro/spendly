package app.spendly.api.job

import app.spendly.api.goal.interest.YieldPosting
import app.spendly.api.goal.repository.GoalRepository
import app.spendly.api.goal.service.GoalService
import app.spendly.api.notification.service.ReserveYieldNotifier
import java.time.YearMonth
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Service

private val log = LoggerFactory.getLogger(ReserveYieldJob::class.java)

data class ReserveYieldJobResult(val posted: Int, val waitingForCdi: Int, val failed: Int)

@Service
class ReserveYieldJob(
    private val goals: GoalRepository,
    private val service: GoalService,
    private val notifier: ReserveYieldNotifier,
) {

    fun run(month: YearMonth): ReserveYieldJobResult {
        var posted = 0
        var waiting = 0
        var failed = 0
        goals.findActiveReserveIds().forEach { id ->
            try {
                when (val outcome = service.postMonthlyYield(id, month)) {
                    is YieldPosting.Posted -> {
                        posted++
                        notifier.notify(outcome)
                    }
                    YieldPosting.NotReady -> waiting++
                    YieldPosting.Skipped -> Unit
                }
            } catch (e: RuntimeException) {
                failed++
                log.warn("Falha ao lançar o rendimento da reserva {}: {}", id, e::class.simpleName)
            }
        }
        return ReserveYieldJobResult(posted, waiting, failed)
    }
}

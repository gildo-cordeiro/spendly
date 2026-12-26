package app.spendly.api.goal.interest

import java.math.BigDecimal
import java.time.Instant
import java.time.LocalDate
import java.util.TreeMap
import java.util.concurrent.atomic.AtomicReference
import org.springframework.stereotype.Service

private const val NON_BUSINESS_GAP_DAYS = 7L

@Service
class CdiRateService(
    private val store: CdiRateStore,
    private val source: CdiRateSource,
    private val properties: CdiRateProperties,
) {
    private val lastAttempt = AtomicReference<Instant?>(null)

    /** Taxas diárias do CDI entre as datas; consulta o Banco Central só do que falta e guarda no banco. */
    fun ratesBetween(from: LocalDate, to: LocalDate): TreeMap<LocalDate, BigDecimal> {
        refreshIfNeeded(from, to)
        return TreeMap(store.load(from, to))
    }

    private fun refreshIfNeeded(from: LocalDate, to: LocalDate) {
        val covered = store.coveredRange()
        val gaps = buildList {
            if (covered == null) {
                add(from to to)
            } else {
                if (covered.start.minusDays(NON_BUSINESS_GAP_DAYS).isAfter(from)) add(from to covered.start.minusDays(1))
                if (covered.endInclusive.isBefore(to.minusDays(1))) add(covered.endInclusive.plusDays(1) to to)
            }
        }
        if (gaps.isEmpty() || !attemptAllowed()) return
        gaps.forEach { (start, end) -> store.save(source.fetch(start, end)) }
    }

    private fun attemptAllowed(): Boolean {
        val now = Instant.now()
        val previous = lastAttempt.get()
        if (previous != null && previous.plus(properties.refreshInterval).isAfter(now)) return false
        lastAttempt.set(now)
        return true
    }
}

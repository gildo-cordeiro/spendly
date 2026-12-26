package app.spendly.api.goal

import app.spendly.api.goal.domain.ContributionKind
import app.spendly.api.goal.interest.Movement
import app.spendly.api.goal.interest.ReserveYieldCalculator
import java.math.BigDecimal
import java.time.LocalDate
import java.util.TreeMap
import kotlin.math.pow
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test

class ReserveYieldCalculatorTest {

    private val start = LocalDate.of(2026, 6, 1)
    private val daily = BigDecimal("0.0005")

    private fun ratesUntil(last: LocalDate): TreeMap<LocalDate, BigDecimal> =
        TreeMap<LocalDate, BigDecimal>().also { map ->
            generateSequence(start.minusDays(30)) { it.plusDays(1) }.takeWhile { !it.isAfter(last) }.forEach { map[it] = daily }
        }

    private fun grown(cents: Long, days: Int, percent: Int = 100): Double = cents * ((1 + 0.0005 * percent / 100).pow(days) - 1)

    @Test
    fun `depósito com mais de 30 dias paga só IR de 22,5 por cento`() {
        val today = start.plusDays(31)
        val estimate = ReserveYieldCalculator.estimate(
            listOf(Movement(start, 100_000, ContributionKind.DEPOSIT)), 100, ratesUntil(today), today,
        )!!

        val gross = grown(100_000, 30)
        assertEquals(gross, estimate.grossCents.toDouble(), 1.0)
        assertEquals(0, estimate.iofCents)
        assertEquals(gross * 0.225, estimate.irCents.toDouble(), 1.0)
        assertEquals(estimate.grossCents - estimate.irCents, estimate.netCents)
        assertEquals(start, estimate.sinceDate)
        assertEquals(today, estimate.ratesUpTo)
    }

    @Test
    fun `nos primeiros dias o IOF leva a maior parte do rendimento`() {
        val today = start.plusDays(10)
        val estimate = ReserveYieldCalculator.estimate(
            listOf(Movement(start, 100_000, ContributionKind.DEPOSIT)), 100, ratesUntil(today), today,
        )!!

        val gross = grown(100_000, 9)
        assertEquals(gross * 0.66, estimate.iofCents.toDouble(), 1.0)
        assertEquals((gross - estimate.iofCents) * 0.225, estimate.irCents.toDouble(), 1.0)
    }

    @Test
    fun `percentual do CDI muda o rendimento`() {
        val today = start.plusDays(40)
        val movements = listOf(Movement(start, 100_000, ContributionKind.DEPOSIT))
        val full = ReserveYieldCalculator.estimate(movements, 100, ratesUntil(today), today)!!
        val half = ReserveYieldCalculator.estimate(movements, 50, ratesUntil(today), today)!!

        assertEquals(grown(100_000, 39, 50), half.grossCents.toDouble(), 1.0)
        assertTrue(half.grossCents < full.grossCents)
    }

    @Test
    fun `o ajuste ao saldo real zera o rendimento anterior e recomeça dali`() {
        val adjustedAt = start.plusDays(20)
        val today = adjustedAt.plusDays(31)
        val estimate = ReserveYieldCalculator.estimate(
            listOf(
                Movement(start, 100_000, ContributionKind.DEPOSIT),
                Movement(adjustedAt, 500, ContributionKind.YIELD),
            ),
            100, ratesUntil(today), today,
        )!!

        assertEquals(adjustedAt, estimate.sinceDate)
        assertEquals(grown(100_500, 30), estimate.grossCents.toDouble(), 1.0)
    }

    @Test
    fun `retirada sai dos depósitos mais antigos e reduz o rendimento`() {
        val today = start.plusDays(40)
        val withoutWithdrawal = ReserveYieldCalculator.estimate(
            listOf(Movement(start, 100_000, ContributionKind.DEPOSIT)), 100, ratesUntil(today), today,
        )!!
        val withWithdrawal = ReserveYieldCalculator.estimate(
            listOf(
                Movement(start, 100_000, ContributionKind.DEPOSIT),
                Movement(start.plusDays(10), -50_000, ContributionKind.WITHDRAWAL),
            ),
            100, ratesUntil(today), today,
        )!!

        assertTrue(withWithdrawal.grossCents < withoutWithdrawal.grossCents)
        assertTrue(withWithdrawal.grossCents > 0)
    }

    @Test
    fun `sem taxas ou sem movimentações não há estimativa`() {
        val today = start.plusDays(5)
        assertNull(ReserveYieldCalculator.estimate(emptyList(), 100, ratesUntil(today), today))
        assertNull(
            ReserveYieldCalculator.estimate(
                listOf(Movement(start, 1_000, ContributionKind.DEPOSIT)), 100, TreeMap(), today,
            ),
        )
    }

    @Test
    fun `depois da última taxa publicada vale a última nos dias úteis`() {
        val lastPublished = start.plusDays(3)
        val today = start.plusDays(10)
        val estimate = ReserveYieldCalculator.estimate(
            listOf(Movement(start, 100_000, ContributionKind.DEPOSIT)), 100, ratesUntil(lastPublished), today,
        )!!

        assertEquals(lastPublished, estimate.ratesUpTo)
        assertTrue(estimate.grossCents > grown(100_000, 3).toLong())
    }
}

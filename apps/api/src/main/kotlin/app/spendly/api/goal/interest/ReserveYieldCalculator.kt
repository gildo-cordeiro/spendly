package app.spendly.api.goal.interest

import app.spendly.api.goal.domain.ContributionKind
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode
import java.time.DayOfWeek
import java.time.LocalDate
import java.time.temporal.ChronoUnit
import java.util.TreeMap

data class Movement(val date: LocalDate, val amountCents: Long, val kind: ContributionKind)

data class YieldEstimate(
    val sinceDate: LocalDate,
    val grossCents: Long,
    val iofCents: Long,
    val irCents: Long,
    val netCents: Long,
    val cdiPercent: Int,
    val cdiAnnualBasisPoints: Long,
    val ratesUpTo: LocalDate,
)

private val PRECISION = MathContext(20)
private val HUNDRED = BigDecimal(100)
private val BASIS_POINTS = BigDecimal(10_000)
private const val BUSINESS_DAYS_PER_YEAR = 252

/** Percentual do rendimento tomado pelo IOF no dia do resgate (1º ao 30º dia), tabela regressiva oficial. */
private val IOF_PERCENT_BY_DAY = intArrayOf(
    96, 93, 90, 86, 83, 80, 76, 73, 70, 66, 63, 60, 56, 53, 50,
    46, 43, 40, 36, 33, 30, 26, 23, 20, 16, 13, 10, 6, 3, 0,
)

private fun iofRate(ageDays: Long): BigDecimal {
    val index = ageDays.toInt() - 1
    return if (index < 0) BigDecimal.ONE
    else if (index >= IOF_PERCENT_BY_DAY.size) BigDecimal.ZERO
    else BigDecimal(IOF_PERCENT_BY_DAY[index]).divide(HUNDRED)
}

private fun irRate(ageDays: Long): BigDecimal = when {
    ageDays <= 180 -> BigDecimal("0.225")
    ageDays <= 360 -> BigDecimal("0.20")
    ageDays <= 720 -> BigDecimal("0.175")
    else -> BigDecimal("0.15")
}

private class Lot(val date: LocalDate, var principal: BigDecimal, var value: BigDecimal)

/**
 * Estima o rendimento líquido de uma caixinha que paga um percentual do CDI.
 *
 * O saldo no último ajuste (movimentação do tipo rendimento) é tomado como real: o rendimento só conta dali em
 * diante. Sem ajuste, cada depósito rende a partir do próprio dia. Retiradas saem dos depósitos mais antigos.
 * O imposto é provisionado como se tudo fosse resgatado hoje: IOF nos primeiros 30 dias e depois IR regressivo.
 */
object ReserveYieldCalculator {

    fun estimate(
        movements: List<Movement>,
        cdiPercent: Int,
        rates: TreeMap<LocalDate, BigDecimal>,
        today: LocalDate,
    ): YieldEstimate? {
        val ordered = movements.filter { !it.date.isAfter(today) }
        if (ordered.isEmpty() || rates.isEmpty()) return null
        val lastRateDate = rates.lastKey()
        val adjustedAt = ordered.filter { it.kind == ContributionKind.YIELD }.maxOfOrNull { it.date }
        val factor = BigDecimal(cdiPercent).divide(HUNDRED)
        val lots = mutableListOf<Lot>()
        var day = ordered.first().date
        while (!day.isAfter(today)) {
            if (day.isBefore(today) && (adjustedAt == null || day.isAfter(adjustedAt))) {
                dailyRate(day, rates, lastRateDate)?.let { rate ->
                    val growth = BigDecimal.ONE + rate * factor
                    lots.filter { it.date.isBefore(day) }.forEach { it.value = it.value.multiply(growth, PRECISION) }
                }
            }
            ordered.filter { it.date == day }.forEach { apply(it, lots) }
            day = day.plusDays(1)
        }
        return summarize(lots, adjustedAt ?: ordered.first().date, cdiPercent, rates, lastRateDate, today)
    }

    private fun dailyRate(day: LocalDate, rates: TreeMap<LocalDate, BigDecimal>, lastRateDate: LocalDate): BigDecimal? =
        rates[day] ?: if (day.isAfter(lastRateDate) && day.dayOfWeek !in setOf(DayOfWeek.SATURDAY, DayOfWeek.SUNDAY)) {
            rates[lastRateDate]
        } else {
            null
        }

    private fun apply(movement: Movement, lots: MutableList<Lot>) {
        if (movement.amountCents >= 0) {
            val amount = BigDecimal(movement.amountCents)
            lots += Lot(movement.date, amount, amount)
            return
        }
        var remaining = BigDecimal(-movement.amountCents)
        for (lot in lots) {
            if (remaining.signum() <= 0) break
            if (lot.value.signum() <= 0) continue
            val taken = remaining.min(lot.value)
            val share = taken.divide(lot.value, PRECISION)
            lot.principal = lot.principal.multiply(BigDecimal.ONE - share, PRECISION)
            lot.value -= taken
            remaining -= taken
        }
        lots.removeAll { it.value.signum() <= 0 }
    }

    private fun summarize(
        lots: List<Lot>,
        since: LocalDate,
        cdiPercent: Int,
        rates: TreeMap<LocalDate, BigDecimal>,
        lastRateDate: LocalDate,
        today: LocalDate,
    ): YieldEstimate {
        var gross = BigDecimal.ZERO
        var iof = BigDecimal.ZERO
        var ir = BigDecimal.ZERO
        for (lot in lots) {
            val earned = (lot.value - lot.principal).max(BigDecimal.ZERO)
            val age = ChronoUnit.DAYS.between(lot.date, today)
            val iofPart = earned * iofRate(age)
            gross += earned
            iof += iofPart
            ir += (earned - iofPart) * irRate(age)
        }
        val grossCents = cents(gross)
        val iofCents = cents(iof)
        val irCents = cents(ir)
        val annual = (BigDecimal.ONE + rates.getValue(lastRateDate)).pow(BUSINESS_DAYS_PER_YEAR, PRECISION) - BigDecimal.ONE
        return YieldEstimate(
            sinceDate = since,
            grossCents = grossCents,
            iofCents = iofCents,
            irCents = irCents,
            netCents = grossCents - iofCents - irCents,
            cdiPercent = cdiPercent,
            cdiAnnualBasisPoints = (annual * BASIS_POINTS).setScale(0, RoundingMode.HALF_UP).toLong(),
            ratesUpTo = lastRateDate,
        )
    }

    private fun cents(value: BigDecimal): Long = value.setScale(0, RoundingMode.HALF_UP).toLong()
}

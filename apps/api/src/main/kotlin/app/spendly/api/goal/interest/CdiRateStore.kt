package app.spendly.api.goal.interest

import java.math.BigDecimal
import java.time.LocalDate
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Propagation
import org.springframework.transaction.annotation.Transactional

@Component
class CdiRateStore(private val jdbc: JdbcTemplate) {

    @Transactional(readOnly = true, propagation = Propagation.REQUIRES_NEW)
    fun load(from: LocalDate, to: LocalDate): Map<LocalDate, BigDecimal> =
        jdbc.query(
            "select rate_date, daily_rate from cdi_rates where rate_date between ? and ? order by rate_date",
            { rs, _ -> rs.getDate(1).toLocalDate() to rs.getBigDecimal(2) },
            from,
            to,
        ).toMap()

    @Transactional(readOnly = true, propagation = Propagation.REQUIRES_NEW)
    fun coveredRange(): ClosedRange<LocalDate>? =
        jdbc.query("select min(rate_date), max(rate_date) from cdi_rates") { rs, _ ->
            rs.getDate(1)?.toLocalDate()?.let { it..rs.getDate(2).toLocalDate() }
        }.firstOrNull()

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    fun save(rates: Map<LocalDate, BigDecimal>) {
        rates.forEach { (date, rate) ->
            jdbc.update("insert into cdi_rates (rate_date, daily_rate) values (?, ?) on conflict (rate_date) do nothing", date, rate)
        }
    }
}

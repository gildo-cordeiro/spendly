package app.spendly.api.recurring.service

import java.time.YearMonth
import java.util.UUID
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.stereotype.Component

@Component
class RecurringOccurrences(private val jdbc: JdbcTemplate) {

    fun claim(kind: Kind, recurringId: UUID, month: YearMonth): Boolean =
        jdbc.update(
            "insert into recurring_occurrences (kind, recurring_id, month) values (?, ?, ?) on conflict do nothing",
            kind.name,
            recurringId,
            month.atDay(1),
        ) == 1

    fun releaseAfter(kind: Kind, recurringId: UUID, month: YearMonth) {
        jdbc.update(
            "delete from recurring_occurrences where kind = ? and recurring_id = ? and month > ?",
            kind.name,
            recurringId,
            month.atDay(1),
        )
    }

    enum class Kind { EXPENSE, INCOME }
}

package app.spendly.api.recurring.service

import java.time.YearMonth
import java.util.UUID
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.stereotype.Component

@Component
class RecurringOccurrences(private val jdbc: JdbcTemplate) {

    fun isMarked(kind: Kind, recurringId: UUID, month: YearMonth): Boolean =
        jdbc.queryForObject(
            "select count(*) > 0 from recurring_occurrences where kind = ? and recurring_id = ? and month = ?",
            Boolean::class.java,
            kind.name,
            recurringId,
            month.atDay(1),
        ) == true

    fun mark(kind: Kind, recurringId: UUID, month: YearMonth) {
        jdbc.update(
            "insert into recurring_occurrences (kind, recurring_id, month) values (?, ?, ?)",
            kind.name,
            recurringId,
            month.atDay(1),
        )
    }

    enum class Kind { EXPENSE, INCOME }
}

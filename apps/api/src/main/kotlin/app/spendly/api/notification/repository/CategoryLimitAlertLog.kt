package app.spendly.api.notification.repository

import java.sql.Timestamp
import java.time.Instant
import java.util.UUID
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.stereotype.Repository

@Repository
class CategoryLimitAlertLog(private val jdbc: JdbcTemplate) {

    fun reset(categoryId: UUID) {
        jdbc.update("delete from category_limit_alerts where category_id = ?", categoryId)
    }

    fun markSent(categoryId: UUID, month: String, threshold: Long, now: Instant): Boolean =
        jdbc.update(
            """
            insert into category_limit_alerts (category_id, month, threshold_basis_points, sent_at)
            values (?, ?, ?, ?)
            on conflict do nothing
            """,
            categoryId,
            month,
            threshold.toInt(),
            Timestamp.from(now),
        ) > 0
}

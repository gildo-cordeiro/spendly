package app.spendly.api.goal.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.time.LocalDate
import java.util.UUID

@Entity
@Table(name = "goals")
class Goal(
    userId: UUID,
    details: GoalDetails,
    now: Instant,
    sharedAccountId: UUID? = null,
) {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(nullable = false)
    var name: String = details.name
        protected set

    @Column(name = "target_cents", nullable = false)
    var targetCents: Long = details.targetCents
        protected set

    @Column
    var deadline: LocalDate? = details.deadline
        protected set

    @Column(name = "archived_at")
    var archivedAt: Instant? = null
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
        protected set

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    val archived: Boolean get() = archivedAt != null

    fun update(details: GoalDetails, now: Instant) {
        name = details.name
        targetCents = details.targetCents
        deadline = details.deadline
        updatedAt = now
    }

    fun archive(now: Instant) {
        archivedAt = archivedAt ?: now
        updatedAt = now
    }

    fun unarchive(now: Instant) {
        archivedAt = null
        updatedAt = now
    }
}

data class GoalDetails(val name: String, val targetCents: Long, val deadline: LocalDate?)

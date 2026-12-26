package app.spendly.api.goal.domain

import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.time.Instant
import java.time.LocalDate
import java.util.UUID

const val DEFAULT_CDI_PERCENT = 100

@Entity
@Table(name = "goals")
class Goal(
    userId: UUID,
    details: GoalDetails,
    now: Instant,
    sharedAccountId: UUID? = null,
) : UuidEntity() {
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

    @Column(name = "emergency_reserve", nullable = false, updatable = false)
    var emergencyReserve: Boolean = details.reserveTargetMonths != null
        protected set

    @Column(name = "reserve_target_months")
    var reserveTargetMonths: Int? = details.reserveTargetMonths
        protected set

    @Column(name = "cdi_percent", nullable = false)
    var cdiPercent: Int = details.cdiPercent ?: DEFAULT_CDI_PERCENT
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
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
        if (emergencyReserve) {
            reserveTargetMonths = details.reserveTargetMonths ?: reserveTargetMonths
            cdiPercent = details.cdiPercent ?: cdiPercent
        }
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

data class GoalDetails(
    val name: String,
    val targetCents: Long,
    val deadline: LocalDate?,
    val reserveTargetMonths: Int? = null,
    val cdiPercent: Int? = null,
)

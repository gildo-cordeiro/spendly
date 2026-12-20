package app.spendly.api.goal.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.time.LocalDate
import java.util.UUID

@Entity
@Table(name = "goal_contributions")
class GoalContribution(
    goalId: UUID,
    registeredBy: UUID,
    amountCents: Long,
    date: LocalDate,
    now: Instant,
) {
    @Column(name = "goal_id", nullable = false, updatable = false)
    var goalId: UUID = goalId
        protected set

    @Column(name = "registered_by", nullable = false, updatable = false)
    var registeredBy: UUID = registeredBy
        protected set

    @Column(name = "amount_cents", nullable = false, updatable = false)
    var amountCents: Long = amountCents
        protected set

    @Column(name = "contribution_date", nullable = false, updatable = false)
    var date: LocalDate = date
        protected set

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set
}

package app.spendly.api.goal.repository

import app.spendly.api.goal.domain.Goal
import app.spendly.api.sharedaccount.domain.Ownership
import jakarta.persistence.LockModeType
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Lock
import org.springframework.data.jpa.repository.Query

internal const val GOAL_OWNED =
    "((:#{#owner.personal} = true and g.sharedAccountId is null and g.userId = :#{#owner.userId}) " +
        "or g.sharedAccountId = :#{#owner.accountKey})"

interface GoalRepository : JpaRepository<Goal, UUID> {

    @Query("select g from Goal g where g.id = :id and $GOAL_OWNED")
    fun findOwned(id: UUID, owner: Ownership): Goal?

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select g from Goal g where g.id = :id and $GOAL_OWNED")
    fun findOwnedForUpdate(id: UUID, owner: Ownership): Goal?

    @Query("select g from Goal g where $GOAL_OWNED and (:includeArchived = true or g.archivedAt is null) order by g.createdAt desc")
    fun findOfOwner(owner: Ownership, includeArchived: Boolean): List<Goal>

    @Query("select g from Goal g where g.emergencyReserve = true and g.archivedAt is null and $GOAL_OWNED")
    fun findActiveReserve(owner: Ownership): Goal?

    @Query("select g.id from Goal g where g.emergencyReserve = true and g.archivedAt is null")
    fun findActiveReserveIds(): List<UUID>

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select g from Goal g where g.id = :id")
    fun lockById(id: UUID): Goal?
}

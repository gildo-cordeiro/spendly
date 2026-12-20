package app.spendly.api.goal.repository

import app.spendly.api.goal.domain.GoalContribution
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

interface GoalContributionRepository : JpaRepository<GoalContribution, UUID> {

    @Query("select c from GoalContribution c where c.goalId = :goalId order by c.date desc, c.createdAt desc")
    fun findOfGoal(goalId: UUID): List<GoalContribution>

    @Query("select c from GoalContribution c where c.id = :id and c.goalId = :goalId")
    fun findOfGoal(id: UUID, goalId: UUID): GoalContribution?

    @Query("select c.goalId, sum(c.amountCents) from GoalContribution c where c.goalId in :goalIds group by c.goalId")
    fun sumsByGoal(goalIds: Collection<UUID>): List<Array<Any>>
}

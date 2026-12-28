package app.spendly.api.goal.repository

import app.spendly.api.goal.domain.GoalContribution
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.LocalDate
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

interface GoalContributionRepository : JpaRepository<GoalContribution, UUID> {

    @Query("select c from GoalContribution c where c.goalId = :goalId order by c.date desc, c.createdAt desc")
    fun findOfGoal(goalId: UUID): List<GoalContribution>

    fun existsByIncomeId(incomeId: UUID): Boolean

    fun existsByGoalIdAndAutomaticTrueAndDate(goalId: UUID, date: LocalDate): Boolean

    @Query("select c from GoalContribution c where c.id = :id and c.goalId = :goalId")
    fun findOfGoal(id: UUID, goalId: UUID): GoalContribution?

    @Query("select c.goalId, sum(c.amountCents) from GoalContribution c where c.goalId in :goalIds group by c.goalId")
    fun sumsByGoal(goalIds: Collection<UUID>): List<Array<Any>>

    @Query(
        "select coalesce(sum(c.amountCents), 0) from GoalContribution c, Goal g " +
            "where c.goalId = g.id and c.affectsBalance = true and c.date between :start and :end and $GOAL_OWNED",
    )
    fun netTransfersBetween(owner: Ownership, start: LocalDate, end: LocalDate): Long

    @Query(
        "select coalesce(sum(c.amountCents), 0) from GoalContribution c, Goal g " +
            "where c.goalId = g.id and c.kind <> app.spendly.api.goal.domain.ContributionKind.YIELD " +
            "and c.date between :start and :end and $GOAL_OWNED",
    )
    fun netSavedBetween(owner: Ownership, start: LocalDate, end: LocalDate): Long
}

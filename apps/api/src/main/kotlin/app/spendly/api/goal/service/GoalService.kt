package app.spendly.api.goal.service

import app.spendly.api.config.UserTimeZone
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.goal.domain.Goal
import app.spendly.api.goal.domain.GoalContribution
import app.spendly.api.goal.domain.GoalDetails
import app.spendly.api.goal.repository.GoalContributionRepository
import app.spendly.api.goal.repository.GoalRepository
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.user.repository.UserRepository
import java.time.Instant
import java.time.LocalDate
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val FULL_BASIS_POINTS = 10_000L

enum class GoalStatus { IN_PROGRESS, ACHIEVED, OVERDUE }

data class GoalProgress(
    val goal: Goal,
    val savedCents: Long,
    val remainingCents: Long,
    val progressBasisPoints: Long,
    val status: GoalStatus,
)

data class ContributionView(val contribution: GoalContribution, val registeredByName: String)

data class GoalDetail(val progress: GoalProgress, val contributions: List<ContributionView>)

@Service
class GoalService(
    private val goals: GoalRepository,
    private val contributions: GoalContributionRepository,
    private val users: UserRepository,
) {

    @Transactional(readOnly = true)
    fun list(owner: Ownership, includeArchived: Boolean): List<GoalProgress> {
        val found = goals.findOfOwner(owner, includeArchived)
        if (found.isEmpty()) return emptyList()
        val sums = contributions.sumsByGoal(found.map { it.id }).associate { (it[0] as UUID) to (it[1] as Long) }
        return found.map { progressOf(it, sums[it.id] ?: 0) }
    }

    @Transactional(readOnly = true)
    fun get(owner: Ownership, id: UUID): GoalDetail = detail(find(owner, id))

    @Transactional
    fun create(owner: Ownership, details: GoalDetails): GoalDetail =
        detail(goals.save(Goal(owner.userId, details, Instant.now(), owner.sharedAccountId)))

    @Transactional
    fun update(owner: Ownership, id: UUID, details: GoalDetails): GoalDetail =
        detail(find(owner, id).also { it.update(details, Instant.now()) })

    @Transactional
    fun archive(owner: Ownership, id: UUID): GoalDetail = detail(find(owner, id).also { it.archive(Instant.now()) })

    @Transactional
    fun unarchive(owner: Ownership, id: UUID): GoalDetail = detail(find(owner, id).also { it.unarchive(Instant.now()) })

    @Transactional
    fun contribute(owner: Ownership, id: UUID, amountCents: Long, date: LocalDate): GoalDetail {
        val goal = find(owner, id)
        if (goal.archived) throw ApiException(ErrorCode.GOAL_ARCHIVED)
        contributions.save(GoalContribution(goal.id, owner.userId, amountCents, date, Instant.now()))
        return detail(goal)
    }

    @Transactional
    fun removeContribution(owner: Ownership, id: UUID, contributionId: UUID): GoalDetail {
        val goal = find(owner, id)
        contributions.delete(contributions.findOfGoal(contributionId, goal.id) ?: throw ApiException(ErrorCode.NOT_FOUND))
        contributions.flush()
        return detail(goal)
    }

    private fun detail(goal: Goal): GoalDetail {
        val items = contributions.findOfGoal(goal.id)
        val names = users.findAllById(items.map { it.registeredBy }.toSet()).associate { it.id to it.name }
        return GoalDetail(
            progressOf(goal, items.sumOf { it.amountCents }),
            items.map { ContributionView(it, names[it.registeredBy].orEmpty()) },
        )
    }

    private fun progressOf(goal: Goal, savedCents: Long): GoalProgress {
        val achieved = savedCents >= goal.targetCents
        val overdue = !achieved && goal.deadline?.isBefore(LocalDate.now(UserTimeZone.zone)) == true
        return GoalProgress(
            goal = goal,
            savedCents = savedCents,
            remainingCents = maxOf(0, goal.targetCents - savedCents),
            progressBasisPoints = minOf(savedCents, goal.targetCents) * FULL_BASIS_POINTS / goal.targetCents,
            status = when {
                achieved -> GoalStatus.ACHIEVED
                overdue -> GoalStatus.OVERDUE
                else -> GoalStatus.IN_PROGRESS
            },
        )
    }

    private fun find(owner: Ownership, id: UUID): Goal = goals.findOwned(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)
}

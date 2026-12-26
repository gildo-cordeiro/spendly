package app.spendly.api.goal.service

import app.spendly.api.config.UserTimeZone
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.goal.domain.Goal
import app.spendly.api.goal.domain.GoalContribution
import app.spendly.api.goal.domain.GoalDetails
import app.spendly.api.goal.repository.GoalContributionRepository
import app.spendly.api.goal.repository.GoalRepository
import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.summary.service.MonthlySummaryService
import app.spendly.api.user.repository.UserRepository
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.dao.DataIntegrityViolationException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val FULL_BASIS_POINTS = 10_000L
private const val HUNDREDTHS = 100L
private const val ESSENTIAL_LOOKBACK_MONTHS = 3

enum class GoalStatus { IN_PROGRESS, ACHIEVED, OVERDUE }

data class GoalProgress(
    val goal: Goal,
    val targetCents: Long,
    val monthlyEssentialCents: Long?,
    val coverageMonthsHundredths: Long?,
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
    private val summaries: MonthlySummaryService,
) {

    @Transactional(readOnly = true)
    fun list(owner: Ownership, includeArchived: Boolean): List<GoalProgress> {
        val found = goals.findOfOwner(owner, includeArchived)
        if (found.isEmpty()) return emptyList()
        val sums = contributions.sumsByGoal(found.map { it.id }).associate { (it[0] as UUID) to (it[1] as Long) }
        val essential = if (found.any { it.emergencyReserve }) monthlyEssentialCents(owner) else 0L
        return found.map { progressOf(it, sums[it.id] ?: 0, essential) }
    }

    @Transactional(readOnly = true)
    fun get(owner: Ownership, id: UUID): GoalDetail = detail(owner, find(owner, id))

    @Transactional
    fun create(owner: Ownership, details: GoalDetails): GoalDetail {
        val resolved = resolveReserveTarget(owner, details)
        if (resolved.reserveTargetMonths != null && goals.findActiveReserve(owner) != null) {
            throw ApiException(ErrorCode.GOAL_RESERVE_EXISTS)
        }
        val saved = try {
            goals.saveAndFlush(Goal(owner.userId, resolved, Instant.now(), owner.sharedAccountId))
        } catch (_: DataIntegrityViolationException) {
            throw ApiException(ErrorCode.GOAL_RESERVE_EXISTS)
        }
        return detail(owner, saved)
    }

    @Transactional
    fun update(owner: Ownership, id: UUID, details: GoalDetails): GoalDetail {
        val goal = find(owner, id)
        val resolved = if (goal.emergencyReserve) {
            resolveReserveTarget(
                owner,
                details.copy(
                    targetCents = details.targetCents.takeIf { it > 0 } ?: goal.targetCents,
                    reserveTargetMonths = details.reserveTargetMonths ?: goal.reserveTargetMonths,
                ),
            )
        } else {
            if (details.targetCents <= 0) throw ApiException(ErrorCode.GOAL_TARGET_REQUIRED)
            details.copy(reserveTargetMonths = null)
        }
        return detail(owner, goal.also { it.update(resolved, Instant.now()) })
    }

    @Transactional
    fun archive(owner: Ownership, id: UUID): GoalDetail = detail(owner, find(owner, id).also { it.archive(Instant.now()) })

    @Transactional
    fun unarchive(owner: Ownership, id: UUID): GoalDetail {
        val goal = find(owner, id)
        if (goal.emergencyReserve && goals.findActiveReserve(owner).let { it != null && it.id != goal.id }) {
            throw ApiException(ErrorCode.GOAL_RESERVE_EXISTS)
        }
        return detail(owner, goal.also { it.unarchive(Instant.now()) })
    }

    @Transactional
    fun contribute(owner: Ownership, id: UUID, amountCents: Long, date: LocalDate): GoalDetail {
        val goal = find(owner, id)
        if (goal.archived) throw ApiException(ErrorCode.GOAL_ARCHIVED)
        contributions.save(GoalContribution(goal.id, owner.userId, amountCents, date, Instant.now()))
        return detail(owner, goal)
    }

    @Transactional
    fun withdraw(owner: Ownership, id: UUID, amountCents: Long, date: LocalDate, note: String?): GoalDetail {
        val goal = goals.findOwnedForUpdate(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)
        if (goal.archived) throw ApiException(ErrorCode.GOAL_ARCHIVED)
        val saved = contributions.sumsByGoal(listOf(goal.id)).firstOrNull()?.let { it[1] as Long } ?: 0L
        if (amountCents > saved) throw ApiException(ErrorCode.GOAL_INSUFFICIENT_FUNDS)
        contributions.save(GoalContribution(goal.id, owner.userId, -amountCents, date, Instant.now(), note?.trim()?.ifBlank { null }))
        return detail(owner, goal)
    }

    @Transactional
    fun removeContribution(owner: Ownership, id: UUID, contributionId: UUID): GoalDetail {
        val goal = goals.findOwnedForUpdate(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)
        val item = contributions.findOfGoal(contributionId, goal.id) ?: throw ApiException(ErrorCode.NOT_FOUND)
        val saved = contributions.sumsByGoal(listOf(goal.id)).firstOrNull()?.let { it[1] as Long } ?: 0L
        if (saved - item.amountCents < 0) throw ApiException(ErrorCode.GOAL_INSUFFICIENT_FUNDS)
        contributions.delete(item)
        contributions.flush()
        return detail(owner, goal)
    }

    private fun detail(owner: Ownership, goal: Goal): GoalDetail {
        val items = contributions.findOfGoal(goal.id)
        val names = users.findAllById(items.map { it.registeredBy }.toSet()).associate { it.id to it.name }
        val essential = if (goal.emergencyReserve) monthlyEssentialCents(owner) else 0L
        return GoalDetail(
            progressOf(goal, items.sumOf { it.amountCents }, essential),
            items.map { ContributionView(it, names[it.registeredBy].orEmpty()) },
        )
    }

    private fun resolveReserveTarget(owner: Ownership, details: GoalDetails): GoalDetails {
        val months = details.reserveTargetMonths ?: return details
        val essential = monthlyEssentialCents(owner)
        val target = if (essential > 0) essential * months else details.targetCents.takeIf { it > 0 }
        return details.copy(targetCents = target ?: throw ApiException(ErrorCode.GOAL_TARGET_REQUIRED))
    }

    private fun monthlyEssentialCents(owner: Ownership): Long {
        val current = YearMonth.now(UserTimeZone.zone)
        val totals = (1..ESSENTIAL_LOOKBACK_MONTHS).map { back ->
            summaries.summarize(owner, current.minusMonths(back.toLong())).byBudgetGroup
                .firstOrNull { it.group == BudgetGroup.NEEDS }?.totalCents ?: 0L
        }.filter { it > 0 }
        return if (totals.isEmpty()) 0L else totals.sum() / totals.size
    }

    private fun progressOf(goal: Goal, savedCents: Long, essentialCents: Long): GoalProgress {
        val months = goal.reserveTargetMonths
        val target = maxOf(1L, if (months != null && essentialCents > 0) essentialCents * months else goal.targetCents)
        val saved = maxOf(savedCents, 0L)
        check(target > 0) { "Meta sem valor positivo" }
        val achieved = saved >= target
        val overdue = !achieved && goal.deadline?.isBefore(LocalDate.now(UserTimeZone.zone)) == true
        return GoalProgress(
            goal = goal,
            targetCents = target,
            monthlyEssentialCents = if (goal.emergencyReserve) essentialCents else null,
            coverageMonthsHundredths = if (goal.emergencyReserve && essentialCents > 0) saved * HUNDREDTHS / essentialCents else null,
            savedCents = savedCents,
            remainingCents = maxOf(0, target - savedCents),
            progressBasisPoints = minOf(saved, target) * FULL_BASIS_POINTS / target,
            status = when {
                achieved -> GoalStatus.ACHIEVED
                overdue -> GoalStatus.OVERDUE
                else -> GoalStatus.IN_PROGRESS
            },
        )
    }

    private fun find(owner: Ownership, id: UUID): Goal = goals.findOwned(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)
}

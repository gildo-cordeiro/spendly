package app.spendly.api.planning.service

import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.goal.repository.GoalContributionRepository
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.planning.domain.PlanDetails
import app.spendly.api.planning.repository.MonthlyPlanRepository
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.summary.service.MonthlySummaryService
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val FULL = PlanDetails.FULL_BASIS_POINTS.toLong()
private const val NEAR_LIMIT_BASIS_POINTS = 8_000L

enum class GroupStatus { ON_TRACK, NEAR_LIMIT, EXCEEDED }

data class GroupIndicator(
    val group: BudgetGroup,
    val basisPoints: Int,
    val plannedCents: Long,
    val usedCents: Long,
    val remainingCents: Long,
    val usedBasisPoints: Long,
    val status: GroupStatus,
)

data class PlanIndicators(
    val month: YearMonth,
    val incomeCents: Long,
    val spendingCeilingCents: Long,
    val plan: PlanDetails,
    val groups: List<GroupIndicator>,
    val unclassifiedCents: Long,
)

@Service
class PlanningService(
    private val plans: MonthlyPlanRepository,
    private val summaries: MonthlySummaryService,
    private val incomes: IncomeRepository,
    private val goalContributions: GoalContributionRepository,
) {

    @Transactional(readOnly = true)
    fun indicators(owner: Ownership, month: YearMonth): PlanIndicators {
        val income = incomes.totalOfMonth(owner, month)
        val details = plans.findForMonth(owner, month)?.details ?: PlanDetails.DEFAULT
        val saved = goalContributions.netSavedBetween(owner, month.atDay(1), month.atEndOfMonth()).coerceAtLeast(0)
        val spent = summaries.summarize(owner, month, withSpendable = false).byBudgetGroup.associate { it.group to it.totalCents }
            .toMutableMap().apply { merge(BudgetGroup.SAVINGS, saved, Long::plus) }
        return PlanIndicators(
            month = month,
            incomeCents = income,
            spendingCeilingCents = details.spendingCeilingCents(income),
            plan = details,
            groups = groupsOf(details, income, spent),
            unclassifiedCents = spent[BudgetGroup.UNCLASSIFIED] ?: 0,
        )
    }

    @Transactional
    fun set(owner: Ownership, month: YearMonth, details: PlanDetails): PlanIndicators {
        if (details.needsBasisPoints + details.wantsBasisPoints + details.savingsBasisPoints != PlanDetails.FULL_BASIS_POINTS) {
            throw ApiException(ErrorCode.INVALID_PERCENTAGES)
        }
        val accountId = owner.sharedAccountId
        val id = UUID.randomUUID()
        val now = Instant.now()
        if (accountId == null) {
            plans.upsertPersonal(
                id, owner.userId, month.atDay(1),
                details.needsBasisPoints, details.wantsBasisPoints, details.savingsBasisPoints, now,
            )
        } else {
            plans.upsertShared(
                id, owner.userId, accountId, month.atDay(1),
                details.needsBasisPoints, details.wantsBasisPoints, details.savingsBasisPoints, now,
            )
        }
        return indicators(owner, month)
    }

    @Transactional
    fun repeatPrevious(owner: Ownership, month: YearMonth): PlanIndicators {
        val source = plans.findLatestBefore(owner, month) ?: throw ApiException(ErrorCode.NO_PREVIOUS_PLAN)
        return set(owner, month, source.details)
    }

    @Transactional
    fun remove(owner: Ownership, month: YearMonth) {
        plans.delete(plans.findForMonth(owner, month) ?: throw ApiException(ErrorCode.NOT_FOUND))
    }

    private fun groupsOf(plan: PlanDetails, incomeCents: Long, spent: Map<BudgetGroup, Long>): List<GroupIndicator> =
        plan.plannedCents(incomeCents).map { (group, plannedCents) ->
            val used = spent[group] ?: 0
            val usedBasisPoints = if (plannedCents > 0) used * FULL / plannedCents else 0
            GroupIndicator(
                group = group,
                basisPoints = plan.basisPointsOf(group),
                plannedCents = plannedCents,
                usedCents = used,
                remainingCents = plannedCents - used,
                usedBasisPoints = usedBasisPoints,
                status = when {
                    incomeCents <= 0 -> GroupStatus.ON_TRACK
                    used > plannedCents -> GroupStatus.EXCEEDED
                    usedBasisPoints >= NEAR_LIMIT_BASIS_POINTS -> GroupStatus.NEAR_LIMIT
                    else -> GroupStatus.ON_TRACK
                },
            )
        }
}

package app.spendly.api.planning.service

import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.planning.domain.MonthlyPlan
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
    val plan: PlanDetails,
    val groups: List<GroupIndicator>,
    val unclassifiedCents: Long,
)

@Service
class PlanningService(
    private val plans: MonthlyPlanRepository,
    private val summaries: MonthlySummaryService,
) {

    @Transactional(readOnly = true)
    fun indicators(owner: Ownership, month: YearMonth): PlanIndicators =
        indicatorsOrNull(owner, month) ?: throw ApiException(ErrorCode.NOT_FOUND)

    @Transactional(readOnly = true)
    fun indicatorsOrNull(owner: Ownership, month: YearMonth): PlanIndicators? {
        val plan = plans.findForMonth(owner, month) ?: return null
        val spent = summaries.summarize(owner, month).byBudgetGroup.associate { it.group to it.totalCents }
        return PlanIndicators(
            month = month,
            plan = plan.details,
            groups = groupsOf(plan.details, spent),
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
                id, owner.userId, month.atDay(1), details.incomeCents,
                details.needsBasisPoints, details.wantsBasisPoints, details.savingsBasisPoints, now,
            )
        } else {
            plans.upsertShared(
                id, owner.userId, accountId, month.atDay(1), details.incomeCents,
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

    private fun groupsOf(plan: PlanDetails, spent: Map<BudgetGroup, Long>): List<GroupIndicator> {
        val wants = plan.incomeCents * plan.wantsBasisPoints / FULL
        val savings = plan.incomeCents * plan.savingsBasisPoints / FULL
        // O resto da divisão fica nas necessidades para os três grupos somarem a renda.
        val planned = mapOf(
            BudgetGroup.NEEDS to plan.incomeCents - wants - savings,
            BudgetGroup.WANTS to wants,
            BudgetGroup.SAVINGS to savings,
        )
        val basisPoints = mapOf(
            BudgetGroup.NEEDS to plan.needsBasisPoints,
            BudgetGroup.WANTS to plan.wantsBasisPoints,
            BudgetGroup.SAVINGS to plan.savingsBasisPoints,
        )
        return planned.map { (group, plannedCents) ->
            val used = spent[group] ?: 0
            val usedBasisPoints = if (plannedCents > 0) used * FULL / plannedCents else 0
            GroupIndicator(
                group = group,
                basisPoints = basisPoints.getValue(group),
                plannedCents = plannedCents,
                usedCents = used,
                remainingCents = plannedCents - used,
                usedBasisPoints = usedBasisPoints,
                status = when {
                    used > plannedCents -> GroupStatus.EXCEEDED
                    usedBasisPoints >= NEAR_LIMIT_BASIS_POINTS -> GroupStatus.NEAR_LIMIT
                    else -> GroupStatus.ON_TRACK
                },
            )
        }
    }
}

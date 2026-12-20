package app.spendly.api.mood.service

import app.spendly.api.budget.repository.BudgetRepository
import app.spendly.api.config.MoodProperties
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.planning.service.GroupStatus
import app.spendly.api.planning.service.PlanningService
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.user.repository.UserRepository
import java.time.YearMonth
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val FULL = 10_000L

enum class Mood { VERY_HAPPY, CALM, WORRIED, SAD }

enum class MoodReasonCode {
    NO_DATA,
    ON_TRACK,
    BUDGET_NEAR_LIMIT,
    BUDGET_EXCEEDED,
    PLAN_GROUP_NEAR_LIMIT,
    PLAN_GROUP_EXCEEDED,
    INCOME_NEAR_LIMIT,
    INCOME_EXCEEDED,
}

data class MoodReason(val code: MoodReasonCode, val usedBasisPoints: Long? = null)

data class MoodAssessment(
    val month: YearMonth,
    val mood: Mood,
    val reasons: List<MoodReason>,
    val nearLimitBasisPoints: Int,
    val healthyBasisPoints: Int,
)

@Service
class MoodService(
    private val installments: ExpenseInstallmentRepository,
    private val budgets: BudgetRepository,
    private val incomes: IncomeRepository,
    private val users: UserRepository,
    private val planning: PlanningService,
    private val properties: MoodProperties,
) {

    @Transactional(readOnly = true)
    fun assess(owner: Ownership, month: YearMonth): MoodAssessment {
        val due = installments.findDueBetween(owner, month.atDay(1), month.atEndOfMonth())
        val spentCents = due.sumOf { it.amountCents }

        val problems = mutableListOf<MoodReason>()
        val ratios = mutableListOf<Long>()

        budgets.findForMonth(owner, month)?.let { budget ->
            val used = spentCents * FULL / budget.amountCents
            ratios += used
            problems += ratioReason(used, MoodReasonCode.BUDGET_NEAR_LIMIT, MoodReasonCode.BUDGET_EXCEEDED)
        }
        planning.indicatorsOrNull(owner, month)?.groups?.forEach { group ->
            ratios += group.usedBasisPoints
            when (group.status) {
                GroupStatus.EXCEEDED -> problems += MoodReason(MoodReasonCode.PLAN_GROUP_EXCEEDED, group.usedBasisPoints)
                GroupStatus.NEAR_LIMIT -> problems += MoodReason(MoodReasonCode.PLAN_GROUP_NEAR_LIMIT, group.usedBasisPoints)
                GroupStatus.ON_TRACK -> Unit
            }
        }
        incomeCents(owner, month)?.takeIf { it > 0 }?.let { income ->
            val used = spentCents * FULL / income
            ratios += used
            problems += ratioReason(used, MoodReasonCode.INCOME_NEAR_LIMIT, MoodReasonCode.INCOME_EXCEEDED)
        }

        val exceeded = problems.any {
            it.code in setOf(
                MoodReasonCode.BUDGET_EXCEEDED,
                MoodReasonCode.PLAN_GROUP_EXCEEDED,
                MoodReasonCode.INCOME_EXCEEDED,
            )
        }
        val (mood, reasons) = when {
            exceeded -> Mood.SAD to problems
            problems.isNotEmpty() -> Mood.WORRIED to problems
            ratios.isEmpty() -> Mood.CALM to listOf(MoodReason(MoodReasonCode.NO_DATA))
            ratios.all { it <= properties.healthyBasisPoints } -> Mood.VERY_HAPPY to listOf(MoodReason(MoodReasonCode.ON_TRACK))
            else -> Mood.CALM to listOf(MoodReason(MoodReasonCode.ON_TRACK))
        }
        return MoodAssessment(month, mood, reasons, properties.nearLimitBasisPoints, properties.healthyBasisPoints)
    }

    private fun ratioReason(used: Long, near: MoodReasonCode, exceeded: MoodReasonCode): List<MoodReason> = when {
        used > FULL -> listOf(MoodReason(exceeded, used))
        used >= properties.nearLimitBasisPoints -> listOf(MoodReason(near, used))
        else -> emptyList()
    }

    private fun incomeCents(owner: Ownership, month: YearMonth): Long? {
        val enabled = users.findByIdOrNull(owner.userId)?.incomeTrackingEnabled == true
        return if (enabled) incomes.totalOfMonth(owner, month) else null
    }
}

package app.spendly.api.mood.service

import app.spendly.api.config.MoodProperties
import app.spendly.api.config.UserTimeZone
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.goal.service.GoalProgress
import app.spendly.api.goal.service.GoalService
import app.spendly.api.goal.service.GoalStatus
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.planning.service.GroupStatus
import app.spendly.api.planning.service.PlanningService
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.LocalDate
import java.time.YearMonth
import java.time.temporal.ChronoUnit
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val FULL = 10_000L

enum class Mood { VERY_HAPPY, CALM, WORRIED, SAD }

enum class MoodReasonCode {
    NO_DATA,
    ON_TRACK,
    PLAN_GROUP_NEAR_LIMIT,
    PLAN_GROUP_EXCEEDED,
    INCOME_NEAR_LIMIT,
    INCOME_EXCEEDED,
    GOAL_BEHIND_SCHEDULE,
    GOAL_OVERDUE,
}

data class MoodReason(val code: MoodReasonCode, val usedBasisPoints: Long? = null)

data class MoodAssessment(
    val month: YearMonth,
    val mood: Mood,
    val reasons: List<MoodReason>,
    val nearLimitBasisPoints: Int,
    val healthyBasisPoints: Int,
    val goalToleranceBasisPoints: Int,
)

private data class GoalSignals(val problems: List<MoodReason>, val onTrackCount: Int, val overdue: Boolean)

@Service
class MoodService(
    private val installments: ExpenseInstallmentRepository,
    private val incomes: IncomeRepository,
    private val planning: PlanningService,
    private val goals: GoalService,
    private val properties: MoodProperties,
) {

    @Transactional(readOnly = true)
    fun assess(owner: Ownership, month: YearMonth): MoodAssessment {
        val due = installments.findDueBetween(owner, month.atDay(1), month.atEndOfMonth())
        val spentCents = due.sumOf { it.amountCents }

        val problems = mutableListOf<MoodReason>()
        val ratios = mutableListOf<Long>()
        var exceeded = false

        fun check(usedBasisPoints: Long, isExceeded: Boolean, near: MoodReasonCode, over: MoodReasonCode) {
            ratios += usedBasisPoints
            when {
                isExceeded -> {
                    exceeded = true
                    problems += MoodReason(over, usedBasisPoints)
                }
                usedBasisPoints >= properties.nearLimitBasisPoints -> problems += MoodReason(near, usedBasisPoints)
            }
        }

        planning.indicators(owner, month).takeIf { it.incomeCents > 0 }?.groups?.forEach { group ->
            check(
                group.usedBasisPoints,
                group.usedCents > group.plannedCents,
                MoodReasonCode.PLAN_GROUP_NEAR_LIMIT,
                MoodReasonCode.PLAN_GROUP_EXCEEDED,
            )
        }
        incomeCents(owner, month).takeIf { it > 0 }?.let { income ->
            check(
                spentCents * FULL / income,
                spentCents > income,
                MoodReasonCode.INCOME_NEAR_LIMIT,
                MoodReasonCode.INCOME_EXCEEDED,
            )
        }

        if (month == YearMonth.now(UserTimeZone.zone)) {
            val goalSignals = goalSignals(owner)
            problems += goalSignals.problems
            repeat(goalSignals.onTrackCount) { ratios += 0L }
            if (goalSignals.overdue) exceeded = true
        }

        val (mood, reasons) = when {
            exceeded -> Mood.SAD to problems
            problems.isNotEmpty() -> Mood.WORRIED to problems
            ratios.isEmpty() -> Mood.CALM to listOf(MoodReason(MoodReasonCode.NO_DATA))
            ratios.all { it <= properties.healthyBasisPoints } -> Mood.VERY_HAPPY to listOf(MoodReason(MoodReasonCode.ON_TRACK))
            else -> Mood.CALM to listOf(MoodReason(MoodReasonCode.ON_TRACK))
        }
        return MoodAssessment(
            month, mood, reasons, properties.nearLimitBasisPoints, properties.healthyBasisPoints, properties.goalToleranceBasisPoints,
        )
    }

    private fun goalSignals(owner: Ownership): GoalSignals {
        val problems = mutableListOf<MoodReason>()
        val today = LocalDate.now(UserTimeZone.zone)
        val active = goals.list(owner, false).filter { it.goal.deadline != null && it.status != GoalStatus.ACHIEVED }
        val overdue = active.filter { it.status == GoalStatus.OVERDUE }
        val (behind, onTrack) = active.filter { it.status == GoalStatus.IN_PROGRESS }.partition { isBehind(it, today) }
        overdue.minOfOrNull { it.progressBasisPoints }?.let { problems += MoodReason(MoodReasonCode.GOAL_OVERDUE, it) }
        behind.minOfOrNull { it.progressBasisPoints }?.let { problems += MoodReason(MoodReasonCode.GOAL_BEHIND_SCHEDULE, it) }
        return GoalSignals(problems, onTrack.size, overdue.isNotEmpty())
    }

    private fun isBehind(progress: GoalProgress, today: LocalDate): Boolean {
        val start = progress.goal.createdAt.atZone(UserTimeZone.zone).toLocalDate()
        val totalDays = ChronoUnit.DAYS.between(start, progress.goal.deadline).coerceAtLeast(1)
        val elapsedDays = ChronoUnit.DAYS.between(start, today).coerceIn(0, totalDays)
        val expectedBasisPoints = elapsedDays * FULL / totalDays
        return progress.progressBasisPoints < expectedBasisPoints - properties.goalToleranceBasisPoints
    }

    private fun incomeCents(owner: Ownership, month: YearMonth): Long = incomes.totalOfMonth(owner, month)
}

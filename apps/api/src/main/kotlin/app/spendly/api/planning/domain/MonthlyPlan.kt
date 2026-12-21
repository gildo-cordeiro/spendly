package app.spendly.api.planning.domain

import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.config.YearMonthConverter
import jakarta.persistence.Column
import jakarta.persistence.Convert
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.time.YearMonth
import java.util.UUID

@Entity
@Table(name = "monthly_plans")
class MonthlyPlan(
    userId: UUID,
    month: YearMonth,
    details: PlanDetails,
    now: Instant,
    sharedAccountId: UUID? = null,
) {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Convert(converter = YearMonthConverter::class)
    @Column(name = "plan_month", nullable = false, updatable = false)
    var month: YearMonth = month
        protected set

    @Column(name = "needs_basis_points", nullable = false)
    var needsBasisPoints: Int = details.needsBasisPoints
        protected set

    @Column(name = "wants_basis_points", nullable = false)
    var wantsBasisPoints: Int = details.wantsBasisPoints
        protected set

    @Column(name = "savings_basis_points", nullable = false)
    var savingsBasisPoints: Int = details.savingsBasisPoints
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
        protected set

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    val details: PlanDetails
        get() = PlanDetails(needsBasisPoints, wantsBasisPoints, savingsBasisPoints)
}

data class PlanDetails(
    val needsBasisPoints: Int,
    val wantsBasisPoints: Int,
    val savingsBasisPoints: Int,
) {
    companion object {
        const val FULL_BASIS_POINTS = 10_000
        const val DEFAULT_NEEDS = 5_000
        const val DEFAULT_WANTS = 3_000
        const val DEFAULT_SAVINGS = 2_000
        val DEFAULT = PlanDetails(DEFAULT_NEEDS, DEFAULT_WANTS, DEFAULT_SAVINGS)
    }

    fun basisPointsOf(group: BudgetGroup): Int = when (group) {
        BudgetGroup.NEEDS -> needsBasisPoints
        BudgetGroup.WANTS -> wantsBasisPoints
        BudgetGroup.SAVINGS -> savingsBasisPoints
        BudgetGroup.UNCLASSIFIED -> 0
    }

    fun spendingCeilingCents(incomeCents: Long): Long {
        val planned = plannedCents(incomeCents)
        return planned.getValue(BudgetGroup.NEEDS) + planned.getValue(BudgetGroup.WANTS)
    }

    fun plannedCents(incomeCents: Long): Map<BudgetGroup, Long> {
        val wants = incomeCents * wantsBasisPoints / FULL_BASIS_POINTS
        val savings = incomeCents * savingsBasisPoints / FULL_BASIS_POINTS
        // O resto da divisão fica nas necessidades para os três grupos somarem a renda.
        return mapOf(
            BudgetGroup.NEEDS to incomeCents - wants - savings,
            BudgetGroup.WANTS to wants,
            BudgetGroup.SAVINGS to savings,
        )
    }
}

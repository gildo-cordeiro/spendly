package app.spendly.api.planning.repository

import app.spendly.api.planning.domain.MonthlyPlan
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

internal const val PLAN_OWNED =
    "((:#{#owner.personal} = true and p.sharedAccountId is null and p.userId = :#{#owner.userId}) " +
        "or p.sharedAccountId = :#{#owner.accountKey})"

interface MonthlyPlanRepository : JpaRepository<MonthlyPlan, UUID> {

    @Query("select p from MonthlyPlan p where $PLAN_OWNED and p.month = :month")
    fun findForMonth(owner: Ownership, month: YearMonth): MonthlyPlan?

    @Query("select p from MonthlyPlan p where $PLAN_OWNED and p.month < :month order by p.month desc limit 1")
    fun findLatestBefore(owner: Ownership, month: YearMonth): MonthlyPlan?

    @Modifying
    @Query(
        """
        insert into monthly_plans (id, user_id, plan_month, income_cents, needs_basis_points, wants_basis_points,
                                   savings_basis_points, created_at, updated_at)
        values (:id, :userId, :monthStart, :incomeCents, :needs, :wants, :savings, :now, :now)
        on conflict (user_id, plan_month) where shared_account_id is null do update
        set income_cents = excluded.income_cents, needs_basis_points = excluded.needs_basis_points,
            wants_basis_points = excluded.wants_basis_points, savings_basis_points = excluded.savings_basis_points,
            updated_at = excluded.updated_at
        """,
        nativeQuery = true,
    )
    fun upsertPersonal(
        id: UUID,
        userId: UUID,
        monthStart: LocalDate,
        incomeCents: Long,
        needs: Int,
        wants: Int,
        savings: Int,
        now: Instant,
    )

    @Modifying
    @Query(
        """
        insert into monthly_plans (id, user_id, shared_account_id, plan_month, income_cents, needs_basis_points,
                                   wants_basis_points, savings_basis_points, created_at, updated_at)
        values (:id, :userId, :accountId, :monthStart, :incomeCents, :needs, :wants, :savings, :now, :now)
        on conflict (shared_account_id, plan_month) where shared_account_id is not null do update
        set income_cents = excluded.income_cents, needs_basis_points = excluded.needs_basis_points,
            wants_basis_points = excluded.wants_basis_points, savings_basis_points = excluded.savings_basis_points,
            updated_at = excluded.updated_at
        """,
        nativeQuery = true,
    )
    fun upsertShared(
        id: UUID,
        userId: UUID,
        accountId: UUID,
        monthStart: LocalDate,
        incomeCents: Long,
        needs: Int,
        wants: Int,
        savings: Int,
        now: Instant,
    )
}

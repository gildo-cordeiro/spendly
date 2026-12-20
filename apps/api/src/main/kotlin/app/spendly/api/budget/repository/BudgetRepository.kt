package app.spendly.api.budget.repository

import app.spendly.api.budget.domain.Budget
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

internal const val BUDGET_OWNED =
    "((:#{#owner.personal} = true and b.sharedAccountId is null and b.userId = :#{#owner.userId}) " +
        "or b.sharedAccountId = :#{#owner.accountKey})"

interface BudgetRepository : JpaRepository<Budget, UUID> {

    @Query("select b from Budget b where $BUDGET_OWNED and b.month = :month")
    fun findForMonth(owner: Ownership, month: YearMonth): Budget?

    @Query("select b from Budget b where $BUDGET_OWNED and b.month < :month order by b.month desc limit 1")
    fun findLatestBefore(owner: Ownership, month: YearMonth): Budget?

    @Modifying
    @Query(
        """
        insert into budgets (id, user_id, budget_month, amount_cents, created_at, updated_at)
        values (:id, :userId, :monthStart, :amountCents, :now, :now)
        on conflict (user_id, budget_month) where shared_account_id is null do update
        set amount_cents = excluded.amount_cents, updated_at = excluded.updated_at
        """,
        nativeQuery = true,
    )
    fun upsertPersonal(id: UUID, userId: UUID, monthStart: LocalDate, amountCents: Long, now: Instant)

    @Modifying
    @Query(
        """
        insert into budgets (id, user_id, shared_account_id, budget_month, amount_cents, created_at, updated_at)
        values (:id, :userId, :accountId, :monthStart, :amountCents, :now, :now)
        on conflict (shared_account_id, budget_month) where shared_account_id is not null do update
        set amount_cents = excluded.amount_cents, updated_at = excluded.updated_at
        """,
        nativeQuery = true,
    )
    fun upsertShared(id: UUID, userId: UUID, accountId: UUID, monthStart: LocalDate, amountCents: Long, now: Instant)
}

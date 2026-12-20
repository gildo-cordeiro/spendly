package app.spendly.api.budget.repository

import app.spendly.api.budget.domain.Budget
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

interface BudgetRepository : JpaRepository<Budget, UUID> {

    fun findByUserIdAndMonth(userId: UUID, month: YearMonth): Budget?

    @Query("select b from Budget b where b.userId = :userId and b.month < :month order by b.month desc limit 1")
    fun findLatestBefore(userId: UUID, month: YearMonth): Budget?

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
    fun upsert(id: UUID, userId: UUID, monthStart: java.time.LocalDate, amountCents: Long, now: Instant)
}

package app.spendly.api.recurring.repository

import app.spendly.api.recurring.domain.RecurringExpense
import app.spendly.api.sharedaccount.domain.Ownership
import jakarta.persistence.LockModeType
import java.time.Instant
import java.time.LocalDate
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Lock
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

internal const val RECURRING_OWNED =
    "((:#{#owner.personal} = true and r.sharedAccountId is null and r.userId = :#{#owner.userId}) " +
        "or r.sharedAccountId = :#{#owner.accountKey})"

interface RecurringExpenseRepository : JpaRepository<RecurringExpense, UUID> {

    @Query("select r from RecurringExpense r where r.id = :id and $RECURRING_OWNED")
    fun findOwned(id: UUID, owner: Ownership): RecurringExpense?

    @Query(
        "select r from RecurringExpense r where $RECURRING_OWNED and (:includeInactive = true or r.active = true) " +
            "order by r.dayOfMonth, lower(r.description)",
    )
    fun findOfOwner(owner: Ownership, includeInactive: Boolean): List<RecurringExpense>

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query(
        "select r from RecurringExpense r where $RECURRING_OWNED and r.active = true " +
            "and r.lastGeneratedMonth < :currentMonth",
    )
    fun findDueForGeneration(owner: Ownership, currentMonth: LocalDate): List<RecurringExpense>

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select r from RecurringExpense r where r.id = :id and $RECURRING_OWNED")
    fun findOwnedForUpdate(id: UUID, owner: Ownership): RecurringExpense?

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select r from RecurringExpense r where r.id = :id")
    fun findByIdForUpdate(id: UUID): RecurringExpense?

    @Query(
        "select count(r) > 0 from RecurringExpense r where $RECURRING_OWNED and r.active = true " +
            "and r.lastGeneratedMonth < :currentMonth",
    )
    fun existsDueForGeneration(owner: Ownership, currentMonth: LocalDate): Boolean

    @Query(
        """
        select exists (
          select 1 from recurring_expenses r
          where ((:#{#owner.personal} = true and r.shared_account_id is null and r.user_id = :#{#owner.userId})
            or r.shared_account_id = :#{#owner.accountKey})
            and r.active = true and r.last_generated_month < :month
            and (r.end_month is null or r.end_month >= :month)
            and not exists (
              select 1 from recurring_occurrences o
              where o.kind = 'EXPENSE' and o.recurring_id = r.id and o.month = :month
            )
        )
        """,
        nativeQuery = true,
    )
    fun existsMissingOccurrence(owner: Ownership, month: LocalDate): Boolean

    @Modifying
    @Query("update RecurringExpense r set r.categoryId = :to, r.updatedAt = :now where r.categoryId = :from")
    fun moveCategory(from: UUID, to: UUID, now: Instant): Int
}

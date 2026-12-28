package app.spendly.api.recurring.repository

import app.spendly.api.recurring.domain.RecurringIncome
import app.spendly.api.sharedaccount.domain.Ownership
import jakarta.persistence.LockModeType
import java.time.LocalDate
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Lock
import org.springframework.data.jpa.repository.Query

internal const val RECURRING_INCOME_OWNED =
    "((:#{#owner.personal} = true and r.sharedAccountId is null and r.userId = :#{#owner.userId}) " +
        "or r.sharedAccountId = :#{#owner.accountKey})"

interface RecurringIncomeRepository : JpaRepository<RecurringIncome, UUID> {

    fun existsByCategoryId(categoryId: UUID): Boolean

    @Query(
        "select r from RecurringIncome r where $RECURRING_INCOME_OWNED and r.active = true and r.categoryId in " +
            "(select c.id from Category c where c.kind = app.spendly.api.category.domain.CategoryKind.INCOME " +
            "and lower(c.name) = 'salário')",
    )
    fun findActiveSalaries(owner: Ownership): List<RecurringIncome>

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query(
        "select r from RecurringIncome r where $RECURRING_INCOME_OWNED and r.active = true " +
            "and r.lastGeneratedMonth < :currentMonth",
    )
    fun findDueForGeneration(owner: Ownership, currentMonth: LocalDate): List<RecurringIncome>

    @Query(
        "select count(r) > 0 from RecurringIncome r where $RECURRING_INCOME_OWNED and r.active = true " +
            "and r.lastGeneratedMonth < :currentMonth",
    )
    fun existsDueForGeneration(owner: Ownership, currentMonth: LocalDate): Boolean

    @Query(
        """
        select exists (
          select 1 from recurring_incomes r
          where ((:#{#owner.personal} = true and r.shared_account_id is null and r.user_id = :#{#owner.userId})
            or r.shared_account_id = :#{#owner.accountKey})
            and r.active = true and r.last_generated_month < :month
            and (r.end_month is null or r.end_month >= :month)
            and not exists (
              select 1 from recurring_occurrences o
              where o.kind = 'INCOME' and o.recurring_id = r.id and o.month = :month
            )
        )
        """,
        nativeQuery = true,
    )
    fun existsMissingOccurrence(owner: Ownership, month: LocalDate): Boolean

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select r from RecurringIncome r where r.id = :id and $RECURRING_INCOME_OWNED")
    fun findOwnedForUpdate(id: UUID, owner: Ownership): RecurringIncome?

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select r from RecurringIncome r where r.id = :id")
    fun findByIdForUpdate(id: UUID): RecurringIncome?
}

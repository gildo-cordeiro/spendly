package app.spendly.api.income.repository

import app.spendly.api.income.domain.Income
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

internal const val INCOME_OWNED =
    "((:#{#owner.personal} = true and i.sharedAccountId is null and i.userId = :#{#owner.userId}) " +
        "or i.sharedAccountId = :#{#owner.accountKey})"

interface IncomeRepository : JpaRepository<Income, UUID> {

    fun existsByCategoryId(categoryId: UUID): Boolean

    fun existsByRecurringIncomeId(recurringIncomeId: UUID): Boolean

    @Modifying
    @Query("update Income i set i.recurringIncomeId = null where i.recurringIncomeId = :recurringIncomeId")
    fun unlinkRecurring(recurringIncomeId: UUID): Int

    @Modifying
    @Query("delete from Income i where i.recurringIncomeId = :recurringIncomeId and i.date > :after")
    fun deleteAfter(recurringIncomeId: UUID, after: LocalDate): Int

    @Query("select i from Income i where i.recurringIncomeId = :recurringIncomeId and i.date > :after")
    fun findFollowing(recurringIncomeId: UUID, after: LocalDate): List<Income>

    @Query("select i from Income i where i.id = :id and $INCOME_OWNED")
    fun findOwned(id: UUID, owner: Ownership): Income?

    @Query("select i from Income i where $INCOME_OWNED and i.referenceMonth = :month order by i.date desc, i.createdAt desc")
    fun findOfMonth(owner: Ownership, month: YearMonth): List<Income>

    @Query("select coalesce(sum(i.amountCents), 0) from Income i where $INCOME_OWNED and i.referenceMonth = :month")
    fun totalOfMonth(owner: Ownership, month: YearMonth): Long

    @Query("select i from Income i where $INCOME_OWNED and i.referenceMonth between :from and :to")
    fun findBetween(owner: Ownership, from: YearMonth, to: YearMonth): List<Income>

    @Query(
        "select coalesce(sum(i.amountCents), 0) from Income i where $INCOME_OWNED and " +
            "((i.receivedOn is not null and i.receivedOn > :after and i.receivedOn <= :until) or " +
            "(i.receivedOn is null and i.date > :after and i.date <= :until))",
    )
    fun totalReceivedBetween(owner: Ownership, after: LocalDate, until: LocalDate): Long

    @Query(
        "select count(i) > 0 from Income i where $INCOME_OWNED and i.date = :date and " +
            "i.receivedOn is not null and i.receivedOn <= :today",
    )
    fun existsReceivedEarly(owner: Ownership, date: LocalDate, today: LocalDate): Boolean

    @Query(
        "select i from Income i where $INCOME_OWNED and i.receivedOn is null and i.date > :after and i.date <= :until " +
            "order by i.date, i.createdAt",
    )
    fun findNotYetReceived(owner: Ownership, after: LocalDate, until: LocalDate): List<Income>

    @Query("select i from Income i where $INCOME_OWNED and i.receivedOn is null and i.date > :after order by i.date, i.createdAt")
    fun findNotYetReceived(owner: Ownership, after: LocalDate): List<Income>
}

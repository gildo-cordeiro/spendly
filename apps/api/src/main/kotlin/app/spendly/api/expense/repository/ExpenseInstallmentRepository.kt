package app.spendly.api.expense.repository

import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.LocalDate
import java.util.UUID
import org.springframework.data.domain.Pageable
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

interface ExpenseInstallmentRepository : JpaRepository<ExpenseInstallment, UUID> {

    fun findByExpenseIdOrderByNumber(expenseId: UUID): List<ExpenseInstallment>

    fun findByExpenseIdInOrderByNumber(expenseIds: Collection<UUID>): List<ExpenseInstallment>

    fun findByExpenseIdAndNumber(expenseId: UUID, number: Int): ExpenseInstallment?

    @Query(
        """
        select i from ExpenseInstallment i
        where i.expenseId in :expenseIds
          and i.number = (select min(j.number) from ExpenseInstallment j where j.expenseId = i.expenseId)
        """,
    )
    fun findFirstOfEach(expenseIds: Collection<UUID>): List<ExpenseInstallment>

    fun existsByExpenseIdAndPaidAtIsNotNull(expenseId: UUID): Boolean

    fun deleteByExpenseId(expenseId: UUID)

    fun deleteByExpenseIdIn(expenseIds: Collection<UUID>)

    @Query(
        """
        select i from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and $EXPENSE_OWNED and i.dueDate between :start and :end
        """,
    )
    fun findDueBetween(owner: Ownership, start: LocalDate, end: LocalDate): List<ExpenseInstallment>

    @Query(
        """
        select coalesce(sum(i.amountCents), 0) from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and $EXPENSE_OWNED and i.paidAt > :since
        """,
    )
    fun totalPaidSince(owner: Ownership, since: Instant): Long

    @Query(
        """
        select i from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and $EXPENSE_OWNED and i.paidAt is null and i.dueDate <= :until
        order by i.dueDate, i.number
        """,
    )
    fun findPendingDueUntil(owner: Ownership, until: LocalDate): List<ExpenseInstallment>

    @Query(
        """
        select i from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and $EXPENSE_OWNED and e.installmentCount > 1
          and i.dueDate > :after and i.paidAt is null
        order by i.dueDate, i.number
        """,
    )
    fun findUpcomingPending(owner: Ownership, after: LocalDate, page: Pageable): List<ExpenseInstallment>

    @Query(
        """
        select i from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and $EXPENSE_OWNED and e.installmentCount > 1
          and exists (
            select 1 from ExpenseInstallment p
            where p.expenseId = i.expenseId and p.dueDate >= :start and (p.paidAt is null or p.dueDate <= :startMonthEnd)
          )
        order by i.dueDate, i.number
        """,
    )
    fun findOfUnsettledPurchases(owner: Ownership, start: LocalDate, startMonthEnd: LocalDate): List<ExpenseInstallment>

    @Query(
        """
        select i from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and $EXPENSE_OWNED and e.cardId = :cardId and i.dueDate between :start and :end
        """,
    )
    fun findOfCardDueBetween(owner: Ownership, cardId: UUID, start: LocalDate, end: LocalDate): List<ExpenseInstallment>

    @Query(
        """
        select new app.spendly.api.expense.repository.CardInstallment(e.cardId, i.dueDate, i.amountCents, i.paidAt)
        from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and $EXPENSE_OWNED and e.cardId is not null and i.dueDate <= :end
          and (i.paidAt is null or i.dueDate >= :paidFrom)
        """,
    )
    fun findCardInstallments(owner: Ownership, end: LocalDate, paidFrom: LocalDate): List<CardInstallment>

    @Query(
        """
        select new app.spendly.api.expense.repository.CardPurchase(
            e.id, e.description, e.date, e.createdAt, i.number, e.installmentCount, i.amountCents, i.paidAt)
        from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and $EXPENSE_OWNED and e.cardId = :cardId and i.dueDate between :start and :end
        order by e.createdAt desc, e.date desc, e.description, i.number, e.id
        """,
    )
    fun findCardPurchasesDueBetween(owner: Ownership, cardId: UUID, start: LocalDate, end: LocalDate): List<CardPurchase>
}

data class CardInstallment(val cardId: UUID, val dueDate: LocalDate, val amountCents: Long, val paidAt: Instant?)

data class CardPurchase(
    val expenseId: UUID,
    val description: String,
    val date: LocalDate,
    val registeredAt: Instant,
    val installmentNumber: Int,
    val installmentCount: Int,
    val amountCents: Long,
    val paidAt: Instant?,
)

package app.spendly.api.expense.repository

import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.sharedaccount.domain.Ownership
import jakarta.persistence.LockModeType
import java.time.Instant
import java.time.LocalDate
import java.util.UUID
import org.springframework.data.jpa.domain.Specification
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.JpaSpecificationExecutor
import org.springframework.data.jpa.repository.Lock
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

internal const val EXPENSE_OWNED =
    "((:#{#owner.personal} = true and e.sharedAccountId is null and e.registeredBy = :#{#owner.userId}) " +
        "or e.sharedAccountId = :#{#owner.accountKey})"

interface ExpenseRepository : JpaRepository<Expense, UUID>, JpaSpecificationExecutor<Expense> {

    @Query("select e from Expense e where e.id = :id and $EXPENSE_OWNED")
    fun findOwned(id: UUID, owner: Ownership): Expense?

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select e from Expense e where e.id = :id and $EXPENSE_OWNED")
    fun findForUpdate(id: UUID, owner: Ownership): Expense?

    @Query(
        "select count(e) > 0 from Expense e where $EXPENSE_OWNED and e.date = :date and e.amountCents = :amountCents " +
            "and e.paymentMethod = :paymentMethod and lower(e.description) = lower(:description)",
    )
    fun existsSimilar(
        owner: Ownership,
        date: LocalDate,
        amountCents: Long,
        paymentMethod: PaymentMethod,
        description: String,
    ): Boolean

    fun existsByCategoryId(categoryId: UUID): Boolean

    fun existsByRecurringExpenseId(recurringExpenseId: UUID): Boolean

    @Modifying
    @Query("update Expense e set e.recurringExpenseId = null where e.recurringExpenseId = :recurringExpenseId")
    fun unlinkRecurring(recurringExpenseId: UUID): Int

    @Query(
        "select e.id from Expense e where e.recurringExpenseId = :recurringExpenseId and e.date > :after " +
            "and not exists (select 1 from ExpenseInstallment i where i.expenseId = e.id and i.paidAt is not null)",
    )
    fun findUnpaidAfter(recurringExpenseId: UUID, after: LocalDate): List<UUID>

    @Query("select e.id from Expense e where $EXPENSE_OWNED and e.date = :date")
    fun findIdsPurchasedOn(owner: Ownership, date: LocalDate): Set<UUID>

    @Modifying
    @Query("update Expense e set e.categoryId = :to, e.updatedAt = :now where e.categoryId = :from")
    fun moveCategory(from: UUID, to: UUID, now: Instant): Int

    @Query(
        """
        select new app.spendly.api.expense.repository.CategoryTotal(e.categoryId, sum(i.amountCents))
        from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and $EXPENSE_OWNED and i.dueDate between :start and :end
        group by e.categoryId
        """,
    )
    fun totalsByCategory(owner: Ownership, start: LocalDate, end: LocalDate): List<CategoryTotal>
}

data class CategoryTotal(val categoryId: UUID, val totalCents: Long)

internal object ExpenseFilters {

    fun ownedBy(owner: Ownership) = Specification<Expense> { root, _, cb ->
        if (owner.personal) {
            cb.and(cb.equal(root.get<UUID>("registeredBy"), owner.userId), cb.isNull(root.get<UUID>("sharedAccountId")))
        } else {
            cb.equal(root.get<UUID>("sharedAccountId"), owner.sharedAccountId)
        }
    }

    fun ids(ids: Collection<UUID>) = Specification<Expense> { root, _, _ -> root.get<UUID>("id").`in`(ids) }

    fun category(categoryId: UUID) =
        Specification<Expense> { root, _, cb -> cb.equal(root.get<UUID>("categoryId"), categoryId) }

    fun card(cardId: UUID) =
        Specification<Expense> { root, _, cb -> cb.equal(root.get<UUID>("cardId"), cardId) }

    fun withoutCard() = Specification<Expense> { root, _, cb -> cb.isNull(root.get<UUID>("cardId")) }

    fun paymentMethod(method: PaymentMethod) =
        Specification<Expense> { root, _, cb -> cb.equal(root.get<PaymentMethod>("paymentMethod"), method) }
}

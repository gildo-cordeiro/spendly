package app.spendly.api.expense.repository

import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.domain.ExpenseScope
import app.spendly.api.expense.domain.PaymentMethod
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

interface ExpenseRepository : JpaRepository<Expense, UUID>, JpaSpecificationExecutor<Expense> {

    fun findByIdAndRegisteredBy(id: UUID, registeredBy: UUID): Expense?

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select e from Expense e where e.id = :id and e.registeredBy = :registeredBy")
    fun findForUpdate(id: UUID, registeredBy: UUID): Expense?

    fun existsByCategoryId(categoryId: UUID): Boolean

    @Query("select e.id from Expense e where e.registeredBy = :registeredBy and e.createdAt >= :from and e.createdAt < :until")
    fun findIdsRegisteredBetween(registeredBy: UUID, from: Instant, until: Instant): Set<UUID>

    @Modifying
    @Query("update Expense e set e.categoryId = :to, e.updatedAt = :now where e.categoryId = :from")
    fun moveCategory(from: UUID, to: UUID, now: Instant): Int

    @Query(
        """
        select new app.spendly.api.expense.repository.CategoryTotal(e.categoryId, sum(i.amountCents))
        from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and e.registeredBy = :registeredBy and i.dueDate between :start and :end
          and e.scope in :scopes
        group by e.categoryId
        """,
    )
    fun totalsByCategory(
        registeredBy: UUID,
        start: LocalDate,
        end: LocalDate,
        scopes: Collection<ExpenseScope>,
    ): List<CategoryTotal>
}

data class CategoryTotal(val categoryId: UUID, val totalCents: Long)

internal object ExpenseFilters {

    fun registeredBy(userId: UUID) = Specification<Expense> { root, _, cb -> cb.equal(root.get<UUID>("registeredBy"), userId) }

    fun ids(ids: Collection<UUID>) = Specification<Expense> { root, _, _ -> root.get<UUID>("id").`in`(ids) }

    fun category(categoryId: UUID) =
        Specification<Expense> { root, _, cb -> cb.equal(root.get<UUID>("categoryId"), categoryId) }

    fun scope(scope: ExpenseScope) =
        Specification<Expense> { root, _, cb -> cb.equal(root.get<ExpenseScope>("scope"), scope) }

    fun paymentMethod(method: PaymentMethod) =
        Specification<Expense> { root, _, cb -> cb.equal(root.get<PaymentMethod>("paymentMethod"), method) }
}

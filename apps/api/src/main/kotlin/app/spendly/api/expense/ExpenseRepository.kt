package app.spendly.api.expense

import java.time.Instant
import java.time.LocalDate
import java.util.UUID
import org.springframework.data.jpa.domain.Specification
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.JpaSpecificationExecutor
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

interface ExpenseRepository : JpaRepository<Expense, UUID>, JpaSpecificationExecutor<Expense> {

    fun findByIdAndRegisteredBy(id: UUID, registeredBy: UUID): Expense?

    fun existsByCategoryId(categoryId: UUID): Boolean

    @Modifying
    @Query("update Expense e set e.categoryId = :to, e.updatedAt = :now where e.categoryId = :from")
    fun moveCategory(from: UUID, to: UUID, now: Instant): Int

    @Query(
        """
        select new app.spendly.api.expense.CategoryTotal(e.categoryId, sum(e.amountCents))
        from Expense e
        where e.registeredBy = :registeredBy and e.date between :start and :end and e.scope in :scopes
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

    fun between(start: LocalDate, end: LocalDate) =
        Specification<Expense> { root, _, cb -> cb.between(root.get("date"), start, end) }

    fun category(categoryId: UUID) =
        Specification<Expense> { root, _, cb -> cb.equal(root.get<UUID>("categoryId"), categoryId) }

    fun scope(scope: ExpenseScope) =
        Specification<Expense> { root, _, cb -> cb.equal(root.get<ExpenseScope>("scope"), scope) }

    fun paymentMethod(method: PaymentMethod) =
        Specification<Expense> { root, _, cb -> cb.equal(root.get<PaymentMethod>("paymentMethod"), method) }
}

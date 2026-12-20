package app.spendly.api.expense.repository

import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.domain.ExpenseScope
import java.time.LocalDate
import java.util.UUID
import org.springframework.data.domain.Pageable
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

interface ExpenseInstallmentRepository : JpaRepository<ExpenseInstallment, UUID> {

    fun findByExpenseIdOrderByNumber(expenseId: UUID): List<ExpenseInstallment>

    fun findByExpenseIdInOrderByNumber(expenseIds: Collection<UUID>): List<ExpenseInstallment>

    fun findByExpenseIdAndNumber(expenseId: UUID, number: Int): ExpenseInstallment?

    fun findByExpenseIdInAndNumber(expenseIds: Collection<UUID>, number: Int): List<ExpenseInstallment>

    fun existsByExpenseIdAndPaidAtIsNotNull(expenseId: UUID): Boolean

    fun deleteByExpenseId(expenseId: UUID)

    @Query(
        """
        select i from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and e.registeredBy = :registeredBy and i.dueDate between :start and :end
          and e.scope in :scopes
        """,
    )
    fun findDueBetween(
        registeredBy: UUID,
        start: LocalDate,
        end: LocalDate,
        scopes: Collection<ExpenseScope> = ExpenseScope.entries,
    ): List<ExpenseInstallment>

    @Query(
        """
        select i from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and e.registeredBy = :registeredBy and e.installmentCount > 1
          and i.dueDate > :after and i.paidAt is null and e.scope in :scopes
        order by i.dueDate, i.number
        """,
    )
    fun findUpcomingPending(
        registeredBy: UUID,
        after: LocalDate,
        scopes: Collection<ExpenseScope>,
        page: Pageable,
    ): List<ExpenseInstallment>
}

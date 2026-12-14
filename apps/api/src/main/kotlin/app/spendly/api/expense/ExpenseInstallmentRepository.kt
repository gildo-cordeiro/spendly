package app.spendly.api.expense

import java.time.LocalDate
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

interface ExpenseInstallmentRepository : JpaRepository<ExpenseInstallment, UUID> {

    fun findByExpenseIdOrderByNumber(expenseId: UUID): List<ExpenseInstallment>

    fun findByExpenseIdInOrderByNumber(expenseIds: Collection<UUID>): List<ExpenseInstallment>

    fun findByExpenseIdAndNumber(expenseId: UUID, number: Int): ExpenseInstallment?

    fun existsByExpenseIdAndPaidAtIsNotNull(expenseId: UUID): Boolean

    fun deleteByExpenseId(expenseId: UUID)

    @Query(
        """
        select i from ExpenseInstallment i, Expense e
        where e.id = i.expenseId and e.registeredBy = :registeredBy and i.dueDate between :start and :end
        """,
    )
    fun findDueBetween(registeredBy: UUID, start: LocalDate, end: LocalDate): List<ExpenseInstallment>
}

package app.spendly.api.income.repository

import app.spendly.api.income.domain.Income
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

interface IncomeRepository : JpaRepository<Income, UUID> {

    fun findByIdAndUserId(id: UUID, userId: UUID): Income?

    @Query("select i from Income i where i.userId = :userId and i.referenceMonth = :month order by i.date desc, i.createdAt desc")
    fun findOfMonth(userId: UUID, month: YearMonth): List<Income>

    @Query("select coalesce(sum(i.amountCents), 0) from Income i where i.userId = :userId and i.referenceMonth = :month")
    fun totalOfMonth(userId: UUID, month: YearMonth): Long

    @Query("select i from Income i where i.userId = :userId and i.referenceMonth between :from and :to")
    fun findBetween(userId: UUID, from: YearMonth, to: YearMonth): List<Income>
}

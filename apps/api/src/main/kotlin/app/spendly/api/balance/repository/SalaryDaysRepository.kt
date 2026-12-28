package app.spendly.api.balance.repository

import app.spendly.api.balance.domain.SalaryDays
import app.spendly.api.sharedaccount.domain.Ownership
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

interface SalaryDaysRepository : JpaRepository<SalaryDays, UUID> {

    @Query(
        "select s from SalaryDays s where " +
            "((:#{#owner.personal} = true and s.sharedAccountId is null and s.userId = :#{#owner.userId}) " +
            "or s.sharedAccountId = :#{#owner.accountKey})",
    )
    fun findOf(owner: Ownership): SalaryDays?
}

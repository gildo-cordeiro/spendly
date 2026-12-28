package app.spendly.api.balance.repository

import app.spendly.api.balance.domain.AccountBalance
import app.spendly.api.sharedaccount.domain.Ownership
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

interface AccountBalanceRepository : JpaRepository<AccountBalance, UUID> {

    @Query(
        "select b from AccountBalance b where " +
            "((:#{#owner.personal} = true and b.sharedAccountId is null and b.userId = :#{#owner.userId}) " +
            "or b.sharedAccountId = :#{#owner.accountKey})",
    )
    fun findOf(owner: Ownership): AccountBalance?
}

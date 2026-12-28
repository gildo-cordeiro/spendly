package app.spendly.api.balance.service

import app.spendly.api.balance.domain.AccountBalance
import app.spendly.api.balance.repository.AccountBalanceRepository
import app.spendly.api.config.UserTimeZone
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.income.domain.Income
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.LocalDate
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

data class AccountBalanceState(val configured: Boolean, val futureIncomes: List<Income>)

@Service
class AccountBalanceService(
    private val balances: AccountBalanceRepository,
    private val incomes: IncomeRepository,
) {

    @Transactional(readOnly = true)
    fun state(owner: Ownership, today: LocalDate = LocalDate.now(UserTimeZone.zone)): AccountBalanceState =
        AccountBalanceState(balances.findOf(owner) != null, incomes.findNotYetReceived(owner, today))

    @Transactional
    fun start(
        owner: Ownership,
        balanceCents: Long,
        receivedIncomeIds: Set<UUID>,
        now: Instant = Instant.now(),
        today: LocalDate = LocalDate.now(UserTimeZone.zone),
    ): AccountBalanceState {
        val existing = balances.findOf(owner)
        if (existing == null) {
            balances.save(AccountBalance(owner.userId, owner.sharedAccountId, balanceCents, now, today))
        } else {
            existing.reset(balanceCents, now, today)
        }
        receivedIncomeIds.forEach { id ->
            (incomes.findOwned(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)).markReceived(today)
        }
        return state(owner, today)
    }
}

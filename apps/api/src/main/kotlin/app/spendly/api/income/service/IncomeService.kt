package app.spendly.api.income.service

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.income.domain.Income
import app.spendly.api.income.domain.IncomeDetails
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class IncomeService(private val incomes: IncomeRepository) {

    @Transactional(readOnly = true)
    fun list(owner: Ownership, month: YearMonth): List<Income> = incomes.findOfMonth(owner, month)

    @Transactional(readOnly = true)
    fun get(owner: Ownership, id: UUID): Income = find(owner, id)

    @Transactional
    fun create(owner: Ownership, details: IncomeDetails): Income = incomes.save(Income(owner.userId, details, Instant.now(), owner.sharedAccountId))

    @Transactional
    fun update(owner: Ownership, id: UUID, details: IncomeDetails): Income =
        find(owner, id).also { it.update(details, Instant.now()) }

    @Transactional
    fun delete(owner: Ownership, id: UUID) {
        incomes.delete(find(owner, id))
    }

    private fun find(owner: Ownership, id: UUID): Income =
        incomes.findOwned(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)
}

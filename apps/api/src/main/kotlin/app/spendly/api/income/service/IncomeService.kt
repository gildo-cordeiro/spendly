package app.spendly.api.income.service

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.income.domain.Income
import app.spendly.api.income.domain.IncomeDetails
import app.spendly.api.income.repository.IncomeRepository
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class IncomeService(private val incomes: IncomeRepository) {

    @Transactional(readOnly = true)
    fun list(userId: UUID, month: YearMonth): List<Income> = incomes.findOfMonth(userId, month)

    @Transactional(readOnly = true)
    fun get(userId: UUID, id: UUID): Income = find(userId, id)

    @Transactional
    fun create(userId: UUID, details: IncomeDetails): Income = incomes.save(Income(userId, details, Instant.now()))

    @Transactional
    fun update(userId: UUID, id: UUID, details: IncomeDetails): Income =
        find(userId, id).also { it.update(details, Instant.now()) }

    @Transactional
    fun delete(userId: UUID, id: UUID) {
        incomes.delete(find(userId, id))
    }

    private fun find(userId: UUID, id: UUID): Income =
        incomes.findByIdAndUserId(id, userId) ?: throw ApiException(ErrorCode.NOT_FOUND)
}

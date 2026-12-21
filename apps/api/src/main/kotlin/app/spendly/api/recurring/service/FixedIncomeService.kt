package app.spendly.api.recurring.service

import app.spendly.api.config.UserTimeZone
import app.spendly.api.income.domain.Income
import app.spendly.api.income.domain.IncomeDetails
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.recurring.domain.RecurringIncome
import app.spendly.api.recurring.domain.RecurringIncomeDetails
import app.spendly.api.recurring.repository.RecurringIncomeRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.YearMonth
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Service
import org.springframework.transaction.PlatformTransactionManager
import org.springframework.transaction.TransactionDefinition
import org.springframework.transaction.annotation.Transactional
import org.springframework.transaction.support.TransactionTemplate

@Service
class FixedIncomeService(
    private val recurring: RecurringIncomeRepository,
    private val incomes: IncomeRepository,
    transactionManager: PlatformTransactionManager,
) {
    private val logger = LoggerFactory.getLogger(javaClass)
    private val ownTransaction = TransactionTemplate(transactionManager).apply {
        propagationBehavior = TransactionDefinition.PROPAGATION_REQUIRES_NEW
    }

    fun generateDue(owner: Ownership) {
        val current = YearMonth.now(UserTimeZone.zone)
        if (!recurring.existsDueForGeneration(owner, current.atDay(1))) return
        try {
            ownTransaction.executeWithoutResult { generate(owner, current) }
        } catch (e: RuntimeException) {
            logger.warn("Falha ao gerar as receitas fixas do mês {}", current, e)
        }
    }

    private fun generate(owner: Ownership, current: YearMonth) {
        val now = Instant.now()
        recurring.findDueForGeneration(owner, current.atDay(1)).forEach { fixed ->
            var month = fixed.nextMonthToGenerate()
            while (month <= current) {
                val date = fixed.dueDateIn(month)
                val details = IncomeDetails(fixed.description, fixed.amountCents, date, month, fixed.categoryId)
                val income = Income(fixed.userId, details, now, owner.sharedAccountId)
                income.linkToRecurring(fixed.id)
                incomes.save(income)
                month = month.plusMonths(1)
            }
            fixed.markGenerated(current, now)
        }
    }

    @Transactional
    fun sync(owner: Ownership, income: Income, fixed: Boolean?) {
        val linked = income.recurringIncomeId?.let { recurring.findOwnedForUpdate(it, owner) }
        when {
            fixed == null -> Unit
            fixed && linked != null -> linked.update(detailsOf(income, linked), Instant.now())
            fixed -> link(owner, income)
            linked != null -> stop(linked, income)
        }
    }

    @Transactional
    fun afterDelete(income: Income) {
        val id = income.recurringIncomeId ?: return
        val fixed = recurring.findByIdForUpdate(id) ?: return
        if (!incomes.existsByRecurringIncomeId(id)) fixed.deactivate(Instant.now())
    }

    private fun link(owner: Ownership, income: Income) {
        val details = RecurringIncomeDetails(
            income.description,
            income.amountCents,
            income.categoryId,
            income.date.dayOfMonth,
        )
        val saved = recurring.save(
            RecurringIncome(income.userId, details, Instant.now(), YearMonth.from(income.date), owner.sharedAccountId),
        )
        income.linkToRecurring(saved.id)
    }

    private fun stop(fixed: RecurringIncome, income: Income) {
        fixed.deactivate(Instant.now())
        incomes.unlinkRecurring(fixed.id)
        income.linkToRecurring(null)
    }

    private fun detailsOf(income: Income, fixed: RecurringIncome): RecurringIncomeDetails {
        val sameDay = income.date.dayOfMonth == fixed.dueDateIn(YearMonth.from(income.date)).dayOfMonth
        return RecurringIncomeDetails(
            income.description,
            income.amountCents,
            income.categoryId,
            if (sameDay) fixed.dayOfMonth else income.date.dayOfMonth,
        )
    }
}

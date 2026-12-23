package app.spendly.api.recurring.service

import app.spendly.api.config.UserTimeZone
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.income.domain.Income
import app.spendly.api.income.domain.IncomeDetails
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.recurring.domain.RecurringIncome
import app.spendly.api.recurring.domain.RecurringIncomeDetails
import app.spendly.api.recurring.domain.RecurringScope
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
    private val occurrences: RecurringOccurrences,
    transactionManager: PlatformTransactionManager,
) {
    private val logger = LoggerFactory.getLogger(javaClass)
    private val ownTransaction = TransactionTemplate(transactionManager).apply {
        propagationBehavior = TransactionDefinition.PROPAGATION_REQUIRES_NEW
    }

    fun generateDue(owner: Ownership, through: YearMonth? = null) {
        val current = YearMonth.now(UserTimeZone.zone)
        val target = GenerationHorizon.target(through)
        try {
            if (recurring.existsDueForGeneration(owner, current.atDay(1))) {
                ownTransaction.executeWithoutResult { catchUp(owner, current) }
            }
            if (target > current && recurring.existsMissingOccurrence(owner, target.atDay(1))) {
                ownTransaction.executeWithoutResult { generateMonth(owner, target) }
            }
        } catch (e: RuntimeException) {
            logger.warn("Falha ao gerar as receitas fixas até o mês {}", target, e)
        }
    }

    private fun catchUp(owner: Ownership, current: YearMonth) {
        val now = Instant.now()
        recurring.findDueForGeneration(owner, current.atDay(1)).forEach { fixed ->
            var month = fixed.nextMonthToGenerate()
            while (month <= current) {
                if (fixed.coversMonth(month)) createOccurrence(fixed, month, owner, now)
                month = month.plusMonths(1)
            }
            fixed.markGenerated(current, now)
        }
    }

    private fun generateMonth(owner: Ownership, month: YearMonth) {
        val now = Instant.now()
        recurring.findDueForGeneration(owner, month.atDay(1)).filter { it.coversMonth(month) }.forEach { fixed ->
            createOccurrence(fixed, month, owner, now)
        }
    }

    private fun createOccurrence(fixed: RecurringIncome, month: YearMonth, owner: Ownership, now: Instant) {
        if (!occurrences.claim(RecurringOccurrences.Kind.INCOME, fixed.id, month)) return
        val details = IncomeDetails(fixed.description, fixed.amountCents, fixed.dueDateIn(month), month, fixed.categoryId)
        val income = Income(fixed.userId, details, now, owner.sharedAccountId)
        income.linkToRecurring(fixed.id)
        incomes.save(income)
    }

    @Transactional
    fun sync(
        owner: Ownership,
        income: Income,
        fixed: Boolean?,
        scope: RecurringScope? = null,
        until: YearMonth? = null,
    ) {
        if (fixed == true && until != null && until < YearMonth.from(income.date)) {
            throw ApiException(ErrorCode.VALIDATION_FAILED, "O limite da fixa não pode ser anterior ao mês da receita.")
        }
        val linked = income.recurringIncomeId?.let { recurring.findOwnedForUpdate(it, owner) }
        when {
            fixed == null -> Unit
            fixed && linked != null && scope == RecurringScope.THIS -> Unit
            fixed && linked != null -> updateFromHere(linked, income, until)
            fixed -> link(owner, income, until)
            linked != null -> stop(linked, income)
        }
    }

    @Transactional
    fun afterDelete(income: Income) {
        val id = income.recurringIncomeId ?: return
        val fixed = recurring.findByIdForUpdate(id) ?: return
        if (!incomes.existsByRecurringIncomeId(id)) fixed.deactivate(Instant.now())
    }

    private fun updateFromHere(fixed: RecurringIncome, income: Income, until: YearMonth?) {
        val now = Instant.now()
        fixed.update(detailsOf(income, fixed, until), now)
        if (until != null) {
            occurrences.releaseAfter(RecurringOccurrences.Kind.INCOME, fixed.id, until)
            incomes.deleteAfter(fixed.id, until.atEndOfMonth())
        }
        incomes.findFollowing(fixed.id, YearMonth.from(income.date).atEndOfMonth()).forEach { following ->
            val month = YearMonth.from(following.date)
            following.update(
                IncomeDetails(fixed.description, fixed.amountCents, fixed.dueDateIn(month), month, fixed.categoryId),
                now,
            )
        }
    }

    private fun link(owner: Ownership, income: Income, until: YearMonth?) {
        val details = RecurringIncomeDetails(
            income.description,
            income.amountCents,
            income.categoryId,
            income.date.dayOfMonth,
            until,
        )
        val saved = recurring.save(
            RecurringIncome(income.userId, details, Instant.now(), YearMonth.from(income.date), owner.sharedAccountId),
        )
        income.linkToRecurring(saved.id)
    }

    private fun stop(fixed: RecurringIncome, income: Income) {
        fixed.deactivate(Instant.now())
        val lastKept = maxOf(YearMonth.now(UserTimeZone.zone), YearMonth.from(income.date)).atEndOfMonth()
        incomes.deleteAfter(fixed.id, lastKept)
        incomes.unlinkRecurring(fixed.id)
        income.linkToRecurring(null)
    }

    private fun detailsOf(income: Income, fixed: RecurringIncome, until: YearMonth?): RecurringIncomeDetails {
        val sameDay = income.date.dayOfMonth == fixed.dueDateIn(YearMonth.from(income.date)).dayOfMonth
        return RecurringIncomeDetails(
            income.description,
            income.amountCents,
            income.categoryId,
            if (sameDay) fixed.dayOfMonth else income.date.dayOfMonth,
            until,
        )
    }
}

package app.spendly.api.recurring.service

import app.spendly.api.config.UserTimeZone
import app.spendly.api.card.domain.InvoiceCalendar
import app.spendly.api.card.repository.CardRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseDetails
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.expense.service.InstallmentPlan
import app.spendly.api.recurring.domain.RecurringExpense
import app.spendly.api.recurring.domain.RecurringExpenseDetails
import app.spendly.api.recurring.domain.RecurringScope
import app.spendly.api.recurring.repository.RecurringExpenseRepository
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
class FixedExpenseService(
    private val recurring: RecurringExpenseRepository,
    private val expenses: ExpenseRepository,
    private val installments: ExpenseInstallmentRepository,
    private val cards: CardRepository,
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
            if (target > current) generateAhead(owner, current, target)
        } catch (e: RuntimeException) {
            logger.warn("Falha ao gerar as despesas fixas até o mês {}", target, e)
        }
    }

    private fun generateAhead(owner: Ownership, current: YearMonth, target: YearMonth) {
        var month = maxOf(current.plusMonths(1), target.minusMonths(MONTHS_BEFORE_DUE))
        while (month <= target) {
            if (recurring.existsMissingOccurrence(owner, month.atDay(1))) {
                ownTransaction.executeWithoutResult { generateMonth(owner, month) }
            }
            month = month.plusMonths(1)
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

    @Transactional
    fun sync(
        owner: Ownership,
        expense: Expense,
        fixed: Boolean?,
        scope: RecurringScope? = null,
        until: YearMonth? = null,
    ) {
        if (fixed == true && until != null && until < YearMonth.from(expense.date)) {
            throw ApiException(ErrorCode.VALIDATION_FAILED, "O limite da fixa não pode ser anterior ao mês da despesa.")
        }
        val linked = expense.recurringExpenseId?.let { recurring.findOwnedForUpdate(it, owner) }
        when {
            fixed == null -> Unit
            fixed && expense.installmentCount != 1 -> throw ApiException(ErrorCode.INVALID_INSTALLMENTS)
            fixed && linked != null && scope == RecurringScope.THIS -> Unit
            fixed && linked != null -> updateFromHere(owner, linked, expense, until)
            fixed -> link(owner, expense, until)
            linked != null -> stop(linked, expense)
        }
    }

    @Transactional
    fun afterDelete(expense: Expense) {
        val id = expense.recurringExpenseId ?: return
        val fixed = recurring.findByIdForUpdate(id) ?: return
        if (!expenses.existsByRecurringExpenseId(id)) fixed.setActive(false, Instant.now())
    }

    private fun createOccurrence(fixed: RecurringExpense, month: YearMonth, owner: Ownership, now: Instant) {
        if (!occurrences.claim(RecurringOccurrences.Kind.EXPENSE, fixed.id, month)) return
        val details = ExpenseDetails(
            description = fixed.description,
            amountCents = fixed.amountCents,
            categoryId = fixed.categoryId,
            paymentMethod = fixed.paymentMethod,
            date = fixed.dueDateIn(month),
            installmentCount = 1,
            cardId = fixed.cardId,
            paidBy = fixed.paidBy,
            note = fixed.note,
        )
        val expense = Expense(fixed.userId, details, now, owner.sharedAccountId)
        expense.linkToRecurring(fixed.id)
        expenses.save(expense)
        installments.saveAll(installmentsOf(expense, owner))
    }

    private fun installmentsOf(expense: Expense, owner: Ownership): List<ExpenseInstallment> {
        val card = expense.cardId?.let { cards.findOwned(it, owner) }
        val plan = if (card == null) {
            InstallmentPlan.of(expense.amountCents, 1, expense.date)
        } else {
            InstallmentPlan.of(
                expense.amountCents,
                1,
                InvoiceCalendar.firstDueDate(expense.date, card.closingDay, card.dueDay),
                card.dueDay,
            )
        }
        return plan.map { ExpenseInstallment(expense.id, it) }
    }

    private fun updateFromHere(owner: Ownership, fixed: RecurringExpense, expense: Expense, until: YearMonth?) {
        val now = Instant.now()
        fixed.update(detailsOf(expense, fixed, until), now)
        val afterThisMonth = YearMonth.from(expense.date).atEndOfMonth()
        if (until != null) removeBeyond(fixed, until)
        val followingIds = expenses.findUnpaidAfter(fixed.id, afterThisMonth)
        if (followingIds.isEmpty()) return
        val replanned = mutableListOf<Expense>()
        expenses.findAllById(followingIds).forEach { following ->
            val date = fixed.dueDateIn(YearMonth.from(following.date))
            if (following.amountCents != fixed.amountCents || following.date != date || following.cardId != fixed.cardId) {
                replanned.add(following)
            }
            following.update(
                ExpenseDetails(
                    description = fixed.description,
                    amountCents = fixed.amountCents,
                    categoryId = fixed.categoryId,
                    paymentMethod = fixed.paymentMethod,
                    date = date,
                    installmentCount = 1,
                    cardId = fixed.cardId,
                    paidBy = fixed.paidBy,
                    note = fixed.note.orEmpty(),
                ),
                now,
            )
        }
        if (replanned.isEmpty()) return
        installments.deleteByExpenseIdIn(replanned.map { it.id })
        installments.flush()
        installments.saveAll(replanned.flatMap { installmentsOf(it, owner) })
    }

    private fun link(owner: Ownership, expense: Expense, until: YearMonth?) {
        val details = RecurringExpenseDetails(
            description = expense.description,
            amountCents = expense.amountCents,
            categoryId = expense.categoryId,
            paymentMethod = expense.paymentMethod,
            cardId = expense.cardId,
            dayOfMonth = expense.date.dayOfMonth,
            endMonth = until,
            paidBy = expense.paidBy,
            note = expense.note.orEmpty(),
        )
        val saved = recurring.save(
            RecurringExpense(expense.registeredBy, details, Instant.now(), YearMonth.from(expense.date), owner.sharedAccountId),
        )
        expense.linkToRecurring(saved.id)
    }

    private fun stop(fixed: RecurringExpense, expense: Expense) {
        fixed.setActive(false, Instant.now())
        val lastKept = maxOf(YearMonth.now(UserTimeZone.zone), YearMonth.from(expense.date)).atEndOfMonth()
        val removable = expenses.findUnpaidAfter(fixed.id, lastKept)
        if (removable.isNotEmpty()) {
            installments.deleteByExpenseIdIn(removable)
            expenses.deleteAllById(removable)
        }
        expenses.unlinkRecurring(fixed.id)
        expense.linkToRecurring(null)
    }

    private fun detailsOf(expense: Expense, fixed: RecurringExpense, until: YearMonth?): RecurringExpenseDetails {
        val sameDay = expense.date.dayOfMonth == fixed.dueDateIn(YearMonth.from(expense.date)).dayOfMonth
        return RecurringExpenseDetails(
            description = expense.description,
            amountCents = expense.amountCents,
            categoryId = expense.categoryId,
            paymentMethod = expense.paymentMethod,
            cardId = expense.cardId,
            dayOfMonth = if (sameDay) fixed.dayOfMonth else expense.date.dayOfMonth,
            endMonth = until,
            paidBy = expense.paidBy,
            note = expense.note.orEmpty(),
        )
    }

    private fun removeBeyond(fixed: RecurringExpense, until: YearMonth) {
        occurrences.releaseAfter(RecurringOccurrences.Kind.EXPENSE, fixed.id, until)
        val removable = expenses.findUnpaidAfter(fixed.id, until.atEndOfMonth())
        if (removable.isEmpty()) return
        installments.deleteByExpenseIdIn(removable)
        expenses.deleteAllById(removable)
    }

    private companion object {
        // Compra no cartão pode vencer até dois meses depois: a fatura do mês aberto inclui compras dos anteriores.
        const val MONTHS_BEFORE_DUE = 2L
    }
}

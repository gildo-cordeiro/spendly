package app.spendly.api.expense.service

import app.spendly.api.card.domain.Card
import app.spendly.api.card.domain.InvoiceCalendar
import app.spendly.api.card.repository.CardRepository
import app.spendly.api.category.domain.CategoryDetails
import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.category.service.CategoryService
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.domain.ExpenseDetails
import app.spendly.api.expense.domain.ExpenseInstallment
import app.spendly.api.expense.domain.PaymentMethod
import app.spendly.api.expense.repository.ExpenseFilters
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.notification.service.CoupleActivity
import app.spendly.api.notification.service.CategoryLimitAlerter
import app.spendly.api.notification.service.CoupleActivityRecorder
import app.spendly.api.recurring.service.FixedExpenseService
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.repository.SharedAccountMemberRepository
import app.spendly.api.sharedaccount.service.ProfileResolver
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.domain.Sort
import org.springframework.data.jpa.domain.Specification
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

data class MonthlyExpense(val expense: Expense, val installment: ExpenseInstallment)

@Service
class ExpenseService(
    private val expenses: ExpenseRepository,
    private val installments: ExpenseInstallmentRepository,
    private val categories: CategoryRepository,
    private val cards: CardRepository,
    private val fixedExpenses: FixedExpenseService,
    private val categoryService: CategoryService,
    private val profiles: ProfileResolver,
    private val coupleActivity: CoupleActivityRecorder,
    private val limitAlerts: CategoryLimitAlerter,
    private val members: SharedAccountMemberRepository,
) {

    @Transactional(readOnly = true)
    fun list(
        owner: Ownership,
        month: YearMonth,
        categoryId: UUID?,
        paymentMethod: PaymentMethod?,
        cardFilter: CardFilter? = null,
    ): List<MonthlyExpense> {
        val dueInMonth = installments.findDueBetween(owner, month.atDay(1), month.atEndOfMonth())
            .associateBy { it.expenseId }
        if (dueInMonth.isEmpty()) return emptyList()
        val filters = listOfNotNull(
            ExpenseFilters.ownedBy(owner),
            ExpenseFilters.ids(dueInMonth.keys),
            categoryId?.let(ExpenseFilters::category),
            paymentMethod?.let(ExpenseFilters::paymentMethod),
            when (cardFilter) {
                is CardFilter.Card -> ExpenseFilters.card(cardFilter.id)
                CardFilter.None -> ExpenseFilters.withoutCard()
                null -> null
            },
        )
        return expenses.findAll(Specification.allOf(filters), NEWEST_FIRST)
            .map { MonthlyExpense(it, dueInMonth.getValue(it.id)) }
    }

    @Transactional(readOnly = true)
    fun daily(owner: Ownership, date: LocalDate): List<MonthlyExpense> {
        val dueOnDate = installments.findDueBetween(owner, date, date).associateBy { it.expenseId }
        val purchasedIds = expenses.findIdsPurchasedOn(owner, date)
        val firstInstallments = installments.findFirstOfEach(purchasedIds - dueOnDate.keys)
            .associateBy { it.expenseId }
        val installmentOf = dueOnDate + firstInstallments
        if (installmentOf.isEmpty()) return emptyList()
        val filters = Specification.allOf(ExpenseFilters.ownedBy(owner), ExpenseFilters.ids(installmentOf.keys))
        return expenses.findAll(filters, NEWEST_FIRST).map { MonthlyExpense(it, installmentOf.getValue(it.id)) }
    }

    @Transactional(readOnly = true)
    fun get(owner: Ownership, id: UUID): Expense = find(owner, id)

    @Transactional
    fun create(owner: Ownership, details: ExpenseDetails): Expense {
        ensureUsableCategory(owner, details.categoryId, current = null)
        ensureUsableCard(owner, details, current = null)
        ensureInstallmentsCoverAmount(details)
        ensureValidPayer(owner, details)
        val expense = expenses.save(Expense(owner.userId, details, Instant.now(), owner.sharedAccountId))
        createInstallments(expense, owner)
        fixedExpenses.sync(owner, expense, details.recurring ?: false, until = details.recurringUntil)
        owner.sharedAccountId?.let {
            coupleActivity.record(CoupleActivity.ExpenseAdded(owner.userId, it, details.description, details.amountCents))
        }
        limitAlerts.checkAfterCommit(expense.categoryId)
        return expense
    }

    @Transactional
    fun update(owner: Ownership, id: UUID, details: ExpenseDetails): Expense {
        val expense = findForUpdate(owner, id)
        ensureUsableCategory(owner, details.categoryId, current = expense.categoryId)
        ensureUsableCard(owner, details, current = expense.cardId)
        ensureInstallmentsCoverAmount(details)
        ensureValidPayer(owner, details)
        val replanned = expense.amountCents != details.amountCents ||
            expense.date != details.date ||
            expense.installmentCount != details.installmentCount ||
            expense.firstInstallmentNumber != details.firstInstallmentNumber ||
            expense.cardId != details.cardId
        if (replanned) {
            ensureNoPaidInstallment(expense)
            installments.deleteByExpenseId(expense.id)
            installments.flush()
        }
        expense.update(details, Instant.now())
        if (replanned) createInstallments(expense, owner)
        fixedExpenses.sync(owner, expense, details.recurring, details.recurringScope, details.recurringUntil)
        limitAlerts.checkAfterCommit(expense.categoryId)
        return expense
    }

    @Transactional
    fun move(owner: Ownership, id: UUID, targetProfile: Profile, categoryId: UUID?, cardId: UUID?): Expense {
        if (targetProfile == owner.profile) throw ApiException(ErrorCode.BAD_REQUEST, "A despesa já está neste perfil.")
        val target = profiles.resolve(owner.userId, targetProfile)
        val expense = findForUpdate(owner, id)
        if (!owner.personal && expense.registeredBy != owner.userId) {
            throw ApiException(ErrorCode.FORBIDDEN, "Só quem registrou a despesa do casal pode movê-la.")
        }
        if (expense.recurringExpenseId != null) {
            throw ApiException(ErrorCode.CONFLICT, "Despesa fixa não pode ser movida de perfil.")
        }
        val newCategoryId = categoryIn(owner, target, expense.categoryId, categoryId)
        val newCardId = cardIn(owner, target, expense.cardId, cardId, expense.paymentMethod)
        val replanned = expense.cardId != newCardId
        if (replanned) {
            ensureNoPaidInstallment(expense)
            installments.deleteByExpenseId(expense.id)
            installments.flush()
        }
        expense.moveTo(target.sharedAccountId, newCategoryId, newCardId, Instant.now())
        if (replanned) createInstallments(expense, target)
        limitAlerts.checkAfterCommit(expense.categoryId)
        return expense
    }

    @Transactional
    fun delete(owner: Ownership, id: UUID) {
        val expense = findForUpdate(owner, id)
        ensureNoPaidInstallment(expense)
        installments.deleteByExpenseId(expense.id)
        expenses.delete(expense)
        expenses.flush()
        fixedExpenses.afterDelete(expense)
    }

    @Transactional
    fun markInstallment(owner: Ownership, id: UUID, number: Int, paid: Boolean): Expense {
        val expense = findForUpdate(owner, id)
        val installment = installments.findByExpenseIdAndNumber(expense.id, number)
            ?: throw ApiException(ErrorCode.NOT_FOUND)
        if (paid) installment.markPaid(Instant.now()) else installment.markPending()
        return expense
    }

    private fun categoryIn(source: Ownership, target: Ownership, current: UUID, requested: UUID?): UUID {
        if (requested != null) {
            ensureUsableCategory(target, requested, current = null)
            return requested
        }
        val original = categories.findOwned(current, source) ?: throw ApiException(ErrorCode.INVALID_CATEGORY)
        val sameName = categories.findActiveOwned(target, CategoryKind.EXPENSE)
            .firstOrNull { it.name.equals(original.name, ignoreCase = true) }
        val details = CategoryDetails(original.name, original.color, original.icon, original.budgetGroup)
        return (sameName ?: categoryService.create(target, details)).id
    }

    private fun cardIn(source: Ownership, target: Ownership, current: UUID?, requested: UUID?, method: PaymentMethod): UUID? {
        if (requested != null) {
            val card = cards.findOwned(requested, target)
            if (method != PaymentMethod.CREDIT || card == null || card.isArchived) throw ApiException(ErrorCode.INVALID_CARD)
            return requested
        }
        val original = current?.let { cards.findOwned(it, source) } ?: return null
        return cards.findActiveOwned(target).firstOrNull { it.name.equals(original.name, ignoreCase = true) }?.id
    }

    private fun createInstallments(expense: Expense, owner: Ownership) {
        val card = expense.cardId?.let { cards.findOwned(it, owner) }
        val plan = if (card == null) {
            InstallmentPlan.of(
                expense.amountCents,
                expense.installmentCount,
                expense.date,
                firstNumber = expense.firstInstallmentNumber,
            )
        } else {
            InstallmentPlan.of(
                expense.amountCents,
                expense.installmentCount,
                InvoiceCalendar.firstDueDate(expense.date, card.closingDay, card.dueDay),
                card.dueDay,
                expense.firstInstallmentNumber,
            )
        }
        installments.saveAll(plan.map { ExpenseInstallment(expense.id, it) })
    }

    private fun find(owner: Ownership, id: UUID): Expense =
        expenses.findOwned(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)

    private fun findForUpdate(owner: Ownership, id: UUID): Expense =
        expenses.findForUpdate(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)

    private fun ensureUsableCategory(owner: Ownership, categoryId: UUID, current: UUID?) {
        val category = categories.findOwned(categoryId, owner)
            ?: throw ApiException(ErrorCode.INVALID_CATEGORY)
        if (category.kind != CategoryKind.EXPENSE || (category.isArchived && category.id != current)) {
            throw ApiException(ErrorCode.INVALID_CATEGORY)
        }
    }

    private fun ensureValidPayer(owner: Ownership, details: ExpenseDetails) {
        val payer = details.paidBy ?: return
        val accountId = owner.sharedAccountId
        val valid = if (accountId == null) {
            payer == owner.userId
        } else {
            members.findBySharedAccountIdOrderByJoinedAt(accountId).any { it.userId == payer }
        }
        if (!valid) throw ApiException(ErrorCode.INVALID_PAYER)
    }

    private fun ensureUsableCard(owner: Ownership, details: ExpenseDetails, current: UUID?) {
        val cardId = details.cardId ?: return
        if (details.paymentMethod != PaymentMethod.CREDIT) throw ApiException(ErrorCode.INVALID_CARD)
        val card: Card = cards.findOwned(cardId, owner) ?: throw ApiException(ErrorCode.INVALID_CARD)
        if (card.isArchived && card.id != current) throw ApiException(ErrorCode.INVALID_CARD)
    }

    private fun ensureInstallmentsCoverAmount(details: ExpenseDetails) {
        if (details.amountCents < details.installmentCount || details.firstInstallmentNumber > details.installmentCount) {
            throw ApiException(ErrorCode.INVALID_INSTALLMENTS)
        }
    }

    private fun ensureNoPaidInstallment(expense: Expense) {
        if (installments.existsByExpenseIdAndPaidAtIsNotNull(expense.id)) {
            throw ApiException(ErrorCode.EXPENSE_HAS_PAID_INSTALLMENTS)
        }
    }

    private companion object {
        val NEWEST_FIRST: Sort = Sort.by(Sort.Order.desc("date"), Sort.Order.desc("createdAt"))
    }
}

sealed interface CardFilter {
    data class Card(val id: UUID) : CardFilter
    data object None : CardFilter
}

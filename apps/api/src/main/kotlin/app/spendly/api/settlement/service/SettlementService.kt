package app.spendly.api.settlement.service

import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.domain.Expense
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.income.repository.IncomeRepository
import app.spendly.api.settlement.domain.SettlementPayment
import app.spendly.api.settlement.domain.SettlementRule
import app.spendly.api.settlement.domain.SettlementSettings
import app.spendly.api.settlement.domain.SplitMode
import app.spendly.api.settlement.repository.SettlementPaymentRepository
import app.spendly.api.settlement.repository.SettlementRuleRepository
import app.spendly.api.settlement.repository.SettlementSettingsRepository
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.repository.SharedAccountMemberRepository
import app.spendly.api.summary.service.BasisPoints
import app.spendly.api.user.repository.UserRepository
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val FULL = 10_000
private const val PAYMENT_HISTORY_LIMIT = 50

data class SplitChoice(val mode: SplitMode, val customUserId: UUID?, val customBasisPoints: Int?, val effectiveFrom: YearMonth)

data class SettlementPerson(val userId: UUID, val name: String)

data class SettlementMember(
    val person: SettlementPerson,
    val paidCents: Long,
    val shareBasisPoints: Int,
    val shareCents: Long,
    val settledCents: Long,
    val balanceCents: Long,
)

data class SettlementRuleView(
    val mode: SplitMode,
    val effectiveFrom: YearMonth?,
    val customUserId: UUID?,
    val customBasisPoints: Int?,
)

data class SettlementExpense(
    val expenseId: UUID,
    val date: LocalDate,
    val description: String,
    val categoryName: String,
    val amountCents: Long,
    val paidBy: SettlementPerson,
)

data class SettlementPaymentView(
    val id: UUID,
    val payer: SettlementPerson,
    val receiver: SettlementPerson,
    val amountCents: Long,
    val month: YearMonth,
    val settledOn: LocalDate,
    val note: String?,
)

data class Settlement(
    val month: YearMonth,
    val enabled: Boolean,
    val rule: SettlementRuleView,
    val members: List<SettlementMember>,
    val totalCents: Long,
    val owedCents: Long,
    val debtor: SettlementPerson?,
    val creditor: SettlementPerson?,
    val expenses: List<SettlementExpense>,
    val payments: List<SettlementPaymentView>,
    val peopleInAccount: List<SettlementPerson>,
)

@Service
class SettlementService(
    private val accounts: SharedAccountMemberRepository,
    private val settings: SettlementSettingsRepository,
    private val rules: SettlementRuleRepository,
    private val payments: SettlementPaymentRepository,
    private val installments: ExpenseInstallmentRepository,
    private val expenses: ExpenseRepository,
    private val categories: CategoryRepository,
    private val incomes: IncomeRepository,
    private val users: UserRepository,
) {

    @Transactional(readOnly = true)
    fun get(userId: UUID, month: YearMonth): Settlement {
        val accountId = accountOf(userId)
        val people = peopleOf(accountId)
        val enabled = settings.findByIdOrNull(accountId)?.enabled ?: true
        val rule = rules.findFirstBySharedAccountIdAndEffectiveMonthLessThanEqualOrderByEffectiveMonthDesc(accountId, month)
        val ruleView = rule?.let { SettlementRuleView(it.mode, it.effectiveMonth, it.customUserId, it.customBasisPoints) }
            ?: SettlementRuleView(SplitMode.EQUAL, null, null, null)
        val history = historyOf(accountId, people)
        if (!enabled || people.size != 2) {
            return Settlement(month, enabled, ruleView, emptyList(), 0, 0, null, null, emptyList(), history, people)
        }
        val owner = Ownership(userId, accountId)
        val due = installments.findDueBetween(owner, month.atDay(1), month.atEndOfMonth())
        val expensesById = expenses.findAllById(due.map { it.expenseId }.toSet()).associateBy { it.id }
        val categoriesById = categories.findAllById(expensesById.values.map { it.categoryId }.toSet()).associateBy { it.id }
        val personById = people.associateBy { it.userId }

        val charged = due.mapNotNull { installment ->
            val expense = expensesById[installment.expenseId] ?: return@mapNotNull null
            val payer = payerOf(expense, personById) ?: return@mapNotNull null
            Charge(expense, installment.amountCents, payer)
        }
        val total = charged.sumOf { it.amountCents }
        val paidBy = charged.groupBy { it.payer.userId }.mapValues { (_, items) -> items.sumOf { it.amountCents } }

        val shares = basisPointsOf(rule, month, owner, people)
        val firstShare = total * shares.getValue(people[0].userId) / FULL
        val shareCents = mapOf(people[0].userId to firstShare, people[1].userId to total - firstShare)

        val monthPayments = payments.findBySharedAccountIdAndReferenceMonth(accountId, month)
        val settled = people.associate { person ->
            person.userId to monthPayments.sumOf { payment ->
                when (person.userId) {
                    payment.payerId -> payment.amountCents
                    payment.receiverId -> -payment.amountCents
                    else -> 0L
                }
            }
        }
        val members = people.map { person ->
            val paid = paidBy[person.userId] ?: 0L
            val share = shareCents.getValue(person.userId)
            SettlementMember(
                person,
                paid,
                shares.getValue(person.userId),
                share,
                settled.getValue(person.userId),
                paid - share + settled.getValue(person.userId),
            )
        }
        val debtor = members.minBy { it.balanceCents }
        val creditor = members.maxBy { it.balanceCents }
        val owed = if (debtor.balanceCents < 0) -debtor.balanceCents else 0L
        val items = charged.sortedWith(compareByDescending<Charge> { it.expense.date }.thenBy { it.expense.description }).map {
            SettlementExpense(
                it.expense.id,
                it.expense.date,
                it.expense.description,
                categoriesById[it.expense.categoryId]?.name.orEmpty(),
                it.amountCents,
                it.payer,
            )
        }
        return Settlement(
            month,
            true,
            ruleView,
            members,
            total,
            owed,
            debtor.person.takeIf { owed > 0 },
            creditor.person.takeIf { owed > 0 },
            items,
            history,
            people,
        )
    }

    @Transactional
    fun configure(userId: UUID, enabled: Boolean, split: SplitChoice?) {
        val accountId = accountOf(userId)
        val now = Instant.now()
        val current = settings.findByIdOrNull(accountId)
        if (current == null) settings.save(SettlementSettings(accountId, enabled, now)) else current.change(enabled, now)
        if (split == null) return
        validate(split, peopleOf(accountId))
        val custom = split.mode == SplitMode.CUSTOM
        val customUser = split.customUserId.takeIf { custom }
        val customBasisPoints = split.customBasisPoints.takeIf { custom }
        val existing = rules.findBySharedAccountIdAndEffectiveMonth(accountId, split.effectiveFrom)
        if (existing == null) {
            rules.save(SettlementRule(accountId, split.effectiveFrom, split.mode, customUser, customBasisPoints, now))
        } else {
            existing.change(split.mode, customUser, customBasisPoints)
        }
    }

    @Transactional
    fun addPayment(
        userId: UUID,
        payerId: UUID,
        amountCents: Long,
        month: YearMonth,
        settledOn: LocalDate,
        note: String?,
    ): UUID {
        val accountId = accountOf(userId)
        val people = peopleOf(accountId)
        if (people.size != 2 || people.none { it.userId == payerId }) throw ApiException(ErrorCode.INVALID_PAYER)
        val receiver = people.first { it.userId != payerId }
        val payment = SettlementPayment(
            accountId,
            payerId,
            receiver.userId,
            amountCents,
            month,
            settledOn,
            note?.trim()?.takeIf { it.isNotEmpty() },
            userId,
            Instant.now(),
        )
        return payments.save(payment).id
    }

    @Transactional
    fun deletePayment(userId: UUID, paymentId: UUID) {
        val accountId = accountOf(userId)
        val payment = payments.findByIdAndSharedAccountId(paymentId, accountId) ?: throw ApiException(ErrorCode.NOT_FOUND)
        payments.delete(payment)
    }

    private fun validate(split: SplitChoice, people: List<SettlementPerson>) {
        if (split.mode != SplitMode.CUSTOM) return
        val basisPoints = split.customBasisPoints
        val valid = split.customUserId != null && people.any { it.userId == split.customUserId } &&
            basisPoints != null && basisPoints in 1 until FULL
        if (!valid) throw ApiException(ErrorCode.VALIDATION_FAILED)
    }

    private fun basisPointsOf(
        rule: SettlementRule?,
        month: YearMonth,
        owner: Ownership,
        people: List<SettlementPerson>,
    ): Map<UUID, Int> {
        val equal = people.map { it.userId }.zip(BasisPoints.distribute(listOf(1L, 1L))).toMap()
        if (rule == null) return equal
        return when (rule.mode) {
            SplitMode.INCOME -> {
                val byUser = incomes.findOfMonth(owner, month).groupBy { it.userId }.mapValues { (_, list) -> list.sumOf { it.amountCents } }
                val parts = people.map { byUser[it.userId] ?: 0L }
                if (parts.sum() == 0L) equal else people.map { it.userId }.zip(BasisPoints.distribute(parts)).toMap()
            }
            SplitMode.CUSTOM -> {
                val customUser = rule.customUserId
                val customShare = rule.customBasisPoints
                if (customUser == null || customShare == null || people.none { it.userId == customUser }) {
                    equal
                } else {
                    people.associate { it.userId to if (it.userId == customUser) customShare else FULL - customShare }
                }
            }
            SplitMode.EQUAL -> equal
        }
    }

    private fun payerOf(expense: Expense, people: Map<UUID, SettlementPerson>): SettlementPerson? =
        people[expense.paidBy] ?: people[expense.registeredBy]

    private fun historyOf(accountId: UUID, people: List<SettlementPerson>): List<SettlementPaymentView> {
        val names = people.associateBy { it.userId }
        val recent = payments.findBySharedAccountIdOrderBySettledOnDescCreatedAtDesc(accountId)
            .take(PAYMENT_HISTORY_LIMIT)
        val extraUsers = users.findAllById(recent.flatMap { listOf(it.payerId, it.receiverId) }.toSet() - names.keys)
            .associate { it.id to SettlementPerson(it.id, it.name) }
        val lookup = names + extraUsers
        return recent.map {
            SettlementPaymentView(
                it.id,
                lookup.getValue(it.payerId),
                lookup.getValue(it.receiverId),
                it.amountCents,
                it.referenceMonth,
                it.settledOn,
                it.note,
            )
        }
    }

    private fun peopleOf(accountId: UUID): List<SettlementPerson> {
        val memberships = accounts.findBySharedAccountIdOrderByJoinedAt(accountId)
        val usersById = users.findAllById(memberships.map { it.userId }).associateBy { it.id }
        return memberships.map { SettlementPerson(it.userId, usersById.getValue(it.userId).name) }
    }

    private fun accountOf(userId: UUID): UUID =
        accounts.findByUserId(userId)?.sharedAccountId ?: throw ApiException(ErrorCode.NOT_FOUND)

    private data class Charge(val expense: Expense, val amountCents: Long, val payer: SettlementPerson)
}

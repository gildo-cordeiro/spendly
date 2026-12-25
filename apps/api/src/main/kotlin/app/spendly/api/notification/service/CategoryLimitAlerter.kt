package app.spendly.api.notification.service

import app.spendly.api.category.repository.CategoryRepository
import app.spendly.api.category.service.LimitStatus
import app.spendly.api.category.service.LimitUsage
import app.spendly.api.config.UserTimeZone
import app.spendly.api.expense.repository.ExpenseRepository
import app.spendly.api.notification.domain.CoupleAlertPreferences
import app.spendly.api.notification.push.PushMessage
import app.spendly.api.notification.repository.CategoryLimitAlertLog
import app.spendly.api.notification.repository.CoupleAlertSettingsRepository
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.repository.SharedAccountMemberRepository
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.slf4j.LoggerFactory
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Component
import org.springframework.transaction.PlatformTransactionManager
import org.springframework.transaction.TransactionDefinition
import org.springframework.transaction.support.TransactionSynchronization
import org.springframework.transaction.support.TransactionSynchronizationManager
import org.springframework.transaction.support.TransactionTemplate

private val log = LoggerFactory.getLogger(CategoryLimitAlerter::class.java)

@Component
class CategoryLimitAlerter(
    private val categories: CategoryRepository,
    private val expenses: ExpenseRepository,
    private val members: SharedAccountMemberRepository,
    private val settings: CoupleAlertSettingsRepository,
    private val alertLog: CategoryLimitAlertLog,
    private val delivery: PushDelivery,
    transactionManager: PlatformTransactionManager,
) {

    private val freshTransaction = TransactionTemplate(transactionManager).apply {
        propagationBehavior = TransactionDefinition.PROPAGATION_REQUIRES_NEW
    }

    fun checkAfterCommit(categoryId: UUID) {
        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            check(categoryId)
            return
        }
        TransactionSynchronizationManager.registerSynchronization(
            object : TransactionSynchronization {
                override fun afterCommit() = check(categoryId)
            },
        )
    }

    fun reset(categoryId: UUID) = alertLog.reset(categoryId)

    private fun check(categoryId: UUID) {
        val pending = try {
            freshTransaction.execute { planNotifications(categoryId) }.orEmpty()
        } catch (e: RuntimeException) {
            log.warn("Falha ao avisar o limite da categoria: {}", e::class.simpleName)
            return
        }
        pending.forEach { (recipient, message) ->
            try {
                delivery.toUser(recipient, message)
            } catch (e: RuntimeException) {
                log.warn("Falha ao enviar o aviso de limite: {}", e::class.simpleName)
            }
        }
    }

    private fun planNotifications(categoryId: UUID): List<Pair<UUID, PushMessage>> {
        val category = categories.findByIdOrNull(categoryId) ?: return emptyList()
        val limit = category.monthlyLimitCents ?: return emptyList()
        if (category.isArchived) return emptyList()
        val month = YearMonth.now(UserTimeZone.zone)
        val owner = Ownership(category.userId, category.sharedAccountId)
        val used = expenses.totalsByCategory(owner, month.atDay(1), month.atEndOfMonth())
            .firstOrNull { it.categoryId == categoryId }?.totalCents ?: 0
        val usage = LimitUsage.of(limit, used) ?: return emptyList()
        val crossed = when (usage.status) {
            LimitStatus.ON_TRACK -> return emptyList()
            LimitStatus.NEAR_LIMIT -> listOf(LimitUsage.NEAR_LIMIT_BASIS_POINTS)
            LimitStatus.EXCEEDED -> listOf(LimitUsage.NEAR_LIMIT_BASIS_POINTS, LimitUsage.FULL_BASIS_POINTS)
        }
        val now = Instant.now()
        val firstTimeThresholds = crossed.filter { alertLog.markSent(categoryId, month.toString(), it, now) }
        if (firstTimeThresholds.isEmpty()) return emptyList()
        val exceeded = FULL in firstTimeThresholds
        val recipients = category.sharedAccountId
            ?.let { members.findBySharedAccountIdOrderByJoinedAt(it).map { member -> member.userId } }
            ?: listOf(category.userId)
        val preferences = settings.findByUserIdIn(recipients).associate { it.userId to it.preferences }
        return recipients.mapNotNull { recipient ->
            val prefs = preferences[recipient] ?: CoupleAlertPreferences.DEFAULT
            if (prefs.categoryLimits) {
                recipient to message(category.name, usage, used, limit, exceeded, prefs.showAmount)
            } else {
                null
            }
        }
    }

    private fun message(name: String, usage: LimitUsage, used: Long, limit: Long, exceeded: Boolean, showAmount: Boolean): PushMessage {
        val title = if (exceeded) "$name estourou o limite do mês" else "$name já está em ${usage.usedBasisPoints / 100}% do limite"
        val body = when {
            showAmount -> "${CoupleAlertMessages.money(used)} de ${CoupleAlertMessages.money(limit)} neste mês"
            else -> "Toque para ver"
        }
        return PushMessage(title, body)
    }

    private companion object {
        const val FULL = LimitUsage.FULL_BASIS_POINTS
    }
}

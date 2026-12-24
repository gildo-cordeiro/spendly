package app.spendly.api.notification.service

import app.spendly.api.notification.domain.CoupleAlertPreferences
import app.spendly.api.notification.push.PushMessage
import app.spendly.api.notification.push.PushResult
import app.spendly.api.notification.push.PushSender
import app.spendly.api.notification.repository.CoupleAlertSettingsRepository
import app.spendly.api.notification.repository.DeviceTokenRepository
import app.spendly.api.sharedaccount.repository.SharedAccountMemberRepository
import app.spendly.api.user.repository.UserRepository
import java.math.BigDecimal
import java.text.NumberFormat
import java.util.Locale
import java.util.UUID
import org.slf4j.LoggerFactory
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Component
import org.springframework.transaction.PlatformTransactionManager
import org.springframework.transaction.TransactionDefinition
import org.springframework.transaction.support.TransactionTemplate

private val log = LoggerFactory.getLogger(CoupleAlertDispatcher::class.java)

@Component
class CoupleAlertDispatcher(
    private val members: SharedAccountMemberRepository,
    private val users: UserRepository,
    private val settings: CoupleAlertSettingsRepository,
    private val tokens: DeviceTokenRepository,
    private val sender: PushSender,
    transactionManager: PlatformTransactionManager,
) {

    private val freshTransaction = TransactionTemplate(transactionManager).apply {
        propagationBehavior = TransactionDefinition.PROPAGATION_REQUIRES_NEW
    }

    fun dispatch(activities: List<CoupleActivity>) {
        if (activities.isEmpty()) return
        try {
            deliver(activities)
        } catch (e: RuntimeException) {
            log.warn("Falha ao enviar os avisos do casal: {}", e::class.simpleName)
        }
    }

    private fun deliver(activities: List<CoupleActivity>) {
        activities.groupBy { it.sharedAccountId to it.actorId }.forEach { (key, group) ->
            val (sharedAccountId, actorId) = key
            val actorName = users.findByIdOrNull(actorId)?.name?.substringBefore(' ') ?: "Seu par"
            val recipients = members.findBySharedAccountIdOrderByJoinedAt(sharedAccountId)
                .map { it.userId }
                .filter { it != actorId }
            if (recipients.isEmpty()) return@forEach
            val preferences = settings.findByUserIdIn(recipients).associate { it.userId to it.preferences }
            recipients.forEach { recipient ->
                val prefs = preferences[recipient] ?: CoupleAlertPreferences.DEFAULT
                if (!prefs.enabled) return@forEach
                CoupleAlertMessages.compose(actorName, group, prefs).forEach { message -> push(recipient, message) }
            }
        }
    }

    private fun push(recipient: UUID, message: PushMessage) {
        tokens.findByUserIdIn(listOf(recipient)).forEach { device ->
            if (sender.send(device.token, message) == PushResult.TOKEN_GONE) {
                freshTransaction.executeWithoutResult { tokens.deleteByToken(device.token) }
            }
        }
    }
}

internal object CoupleAlertMessages {

    fun compose(actor: String, activities: List<CoupleActivity>, prefs: CoupleAlertPreferences): List<PushMessage> {
        val expenses = activities.filterIsInstance<CoupleActivity.ExpenseAdded>()
        val incomes = activities.filterIsInstance<CoupleActivity.IncomeAdded>()
        val invoices = activities.filterIsInstance<CoupleActivity.InvoicePaid>()
        return buildList {
            if (prefs.expenses) expenseMessage(actor, expenses, prefs.showAmount)?.let(::add)
            if (prefs.incomes) incomeMessage(actor, incomes, prefs.showAmount)?.let(::add)
            if (prefs.invoices) invoices.forEach { add(invoiceMessage(actor, it, prefs.showAmount)) }
        }
    }

    private fun expenseMessage(actor: String, items: List<CoupleActivity.ExpenseAdded>, showAmount: Boolean): PushMessage? =
        when {
            items.isEmpty() -> null
            items.size > 1 -> PushMessage(
                "$actor lançou ${items.size} compras no Casal",
                if (showAmount) "${money(items.sumOf { it.amountCents })} no total" else "Toque para ver",
            )
            showAmount -> PushMessage("$actor lançou no Casal", "${items[0].description} · ${money(items[0].amountCents)}")
            else -> PushMessage("$actor lançou uma despesa", "No Casal")
        }

    private fun incomeMessage(actor: String, items: List<CoupleActivity.IncomeAdded>, showAmount: Boolean): PushMessage? =
        when {
            items.isEmpty() -> null
            items.size > 1 -> PushMessage(
                "$actor lançou ${items.size} receitas no Casal",
                if (showAmount) "${money(items.sumOf { it.amountCents })} no total" else "Toque para ver",
            )
            showAmount -> PushMessage(
                "$actor lançou receita no Casal",
                "${items[0].description} · ${money(items[0].amountCents)}",
            )
            else -> PushMessage("$actor lançou uma receita", "No Casal")
        }

    private fun invoiceMessage(actor: String, invoice: CoupleActivity.InvoicePaid, showAmount: Boolean) = PushMessage(
        "Fatura paga no Casal",
        if (showAmount) {
            "$actor marcou a fatura do ${invoice.cardName} (${money(invoice.amountCents)}) como paga"
        } else {
            "$actor marcou a fatura do ${invoice.cardName} como paga"
        },
    )

    private fun money(cents: Long): String =
        NumberFormat.getCurrencyInstance(Locale.of("pt", "BR")).format(BigDecimal.valueOf(cents, 2)).replace('\u00a0', ' ')
}

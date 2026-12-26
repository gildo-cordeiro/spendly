package app.spendly.api.notification.service

import app.spendly.api.goal.interest.YieldPosting
import app.spendly.api.notification.domain.CoupleAlertPreferences
import app.spendly.api.notification.push.PushMessage
import app.spendly.api.notification.repository.CoupleAlertSettingsRepository
import app.spendly.api.sharedaccount.repository.SharedAccountMemberRepository
import java.time.format.TextStyle
import java.util.Locale
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component

private val log = LoggerFactory.getLogger(ReserveYieldNotifier::class.java)
private val PT_BR = Locale.forLanguageTag("pt-BR")

@Component
class ReserveYieldNotifier(
    private val members: SharedAccountMemberRepository,
    private val settings: CoupleAlertSettingsRepository,
    private val delivery: PushDelivery,
) {

    fun notify(posting: YieldPosting.Posted) {
        try {
            val recipients = posting.sharedAccountId
                ?.let { members.findBySharedAccountIdOrderByJoinedAt(it).map { member -> member.userId } }
                ?: listOf(posting.ownerId)
            val preferences = settings.findByUserIdIn(recipients).associate { it.userId to it.preferences }
            recipients.forEach { recipient ->
                val prefs = preferences[recipient] ?: CoupleAlertPreferences.DEFAULT
                if (prefs.reserveYield) delivery.toUser(recipient, message(posting, prefs.showAmount))
            }
        } catch (e: RuntimeException) {
            log.warn("Falha ao avisar o rendimento da reserva: {}", e::class.simpleName)
        }
    }

    private fun message(posting: YieldPosting.Posted, showAmount: Boolean): PushMessage {
        val month = posting.month.month.getDisplayName(TextStyle.FULL, PT_BR)
        val body = if (showAmount) {
            "${CoupleAlertMessages.money(posting.amountCents)} em $month, estimado a ${posting.cdiPercent}% do CDI. " +
                "Confira com o saldo do banco e corrija se precisar."
        } else {
            "O rendimento de $month entrou na reserva. Toque para conferir."
        }
        return PushMessage("Rendimento da reserva lançado", body)
    }
}

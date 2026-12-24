package app.spendly.api.notification.service

import app.spendly.api.notification.push.PushMessage
import app.spendly.api.notification.push.PushResult
import app.spendly.api.notification.push.PushSender
import app.spendly.api.notification.repository.DeviceTokenRepository
import java.util.UUID
import org.springframework.stereotype.Component
import org.springframework.transaction.PlatformTransactionManager
import org.springframework.transaction.TransactionDefinition
import org.springframework.transaction.support.TransactionTemplate

@Component
class PushDelivery(
    private val tokens: DeviceTokenRepository,
    private val sender: PushSender,
    transactionManager: PlatformTransactionManager,
) {

    private val freshTransaction = TransactionTemplate(transactionManager).apply {
        propagationBehavior = TransactionDefinition.PROPAGATION_REQUIRES_NEW
    }

    fun toUser(recipient: UUID, message: PushMessage) {
        tokens.findByUserIdIn(listOf(recipient)).forEach { device ->
            if (sender.send(device.token, message) == PushResult.TOKEN_GONE) {
                freshTransaction.executeWithoutResult { tokens.deleteByToken(device.token) }
            }
        }
    }
}

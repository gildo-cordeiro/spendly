package app.spendly.api.notification.push

import org.slf4j.LoggerFactory

private val log = LoggerFactory.getLogger(LoggingPushSender::class.java)

class LoggingPushSender : PushSender {

    override fun send(token: String, message: PushMessage): PushResult {
        log.info("Aviso não enviado (sem FCM_PROJECT_ID): {}", message.title)
        return PushResult.SENT
    }
}

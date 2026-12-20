package app.spendly.api.email

import org.slf4j.LoggerFactory

private val log = LoggerFactory.getLogger(LoggingEmailSender::class.java)

class LoggingEmailSender(private val logBody: Boolean) : EmailSender {

    override fun send(message: EmailMessage) {
        if (logBody) {
            log.info("E-mail não enviado (sem provedor) para {}: {}\n{}", message.to, message.subject, message.textBody)
        } else {
            log.info("E-mail não enviado (sem provedor): {}", message.subject)
        }
    }
}

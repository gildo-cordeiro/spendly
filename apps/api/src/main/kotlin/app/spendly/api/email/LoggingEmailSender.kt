package app.spendly.api.email

import org.slf4j.LoggerFactory
import org.springframework.beans.factory.annotation.Value
import org.springframework.stereotype.Component

private val log = LoggerFactory.getLogger(LoggingEmailSender::class.java)

/**
 * Substituto do envio real até a integração com o Brevo (issue #15). O corpo só vai para o log
 * quando `spendly.email.log-body` está ligado (perfil local), porque carrega tokens.
 */
@Component
class LoggingEmailSender(@Value("\${spendly.email.log-body:false}") private val logBody: Boolean) : EmailSender {

    override fun send(message: EmailMessage) {
        if (logBody) {
            log.info("E-mail não enviado (sem provedor) para {}: {}\n{}", message.to, message.subject, message.textBody)
        } else {
            log.info("E-mail não enviado (sem provedor): {}", message.subject)
        }
    }
}

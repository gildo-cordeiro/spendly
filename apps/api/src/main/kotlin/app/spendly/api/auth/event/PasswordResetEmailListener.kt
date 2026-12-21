package app.spendly.api.auth.event

import app.spendly.api.auth.token.AuthProperties
import app.spendly.api.email.EmailMessage
import app.spendly.api.email.EmailSender
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component
import org.springframework.transaction.event.TransactionalEventListener
import org.springframework.web.util.UriComponentsBuilder

private val log = LoggerFactory.getLogger(PasswordResetEmailListener::class.java)

private val PASSWORD_RESET_EMAIL_BODY = """
    |Olá, %s!
    |
    |Para criar uma nova senha no Spendly, abra o link abaixo:
    |%s
    |
    |O link vale por %d minutos e só pode ser usado uma vez. Se você não pediu a troca, ignore este e-mail.
    |
""".trimMargin()

@Component
internal class PasswordResetEmailListener(
    private val emailSender: EmailSender,
    private val properties: AuthProperties,
) {

    @TransactionalEventListener
    fun on(event: PasswordResetEmailRequested) {
        val link = UriComponentsBuilder.fromUri(properties.passwordResetUrl)
            .queryParam("token", event.token)
            .build()
            .toUriString()
        val message = EmailMessage(
            to = event.email,
            subject = "Redefina sua senha do Spendly",
            textBody = PASSWORD_RESET_EMAIL_BODY.format(event.name, link, properties.passwordResetTtl.toMinutes()),
        )
        try {
            emailSender.send(message)
        } catch (e: RuntimeException) {
            log.warn("Falha ao enviar o e-mail de recuperação de senha: {}", e::class.simpleName)
        }
    }
}

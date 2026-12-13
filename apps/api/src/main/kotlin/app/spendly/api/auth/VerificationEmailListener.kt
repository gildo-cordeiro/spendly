package app.spendly.api.auth

import app.spendly.api.email.EmailMessage
import app.spendly.api.email.EmailSender
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component
import org.springframework.transaction.event.TransactionalEventListener
import org.springframework.web.util.UriComponentsBuilder

private val log = LoggerFactory.getLogger(VerificationEmailListener::class.java)

/** Envia só depois do commit, e uma falha no envio não desfaz o cadastro: o usuário pode pedir reenvio. */
@Component
internal class VerificationEmailListener(
    private val emailSender: EmailSender,
    private val properties: AuthProperties,
) {

    @TransactionalEventListener
    fun on(event: VerificationEmailRequested) {
        val link = UriComponentsBuilder.fromUri(properties.emailVerificationUrl)
            .queryParam("token", event.token)
            .build()
            .toUriString()
        val message = EmailMessage(
            to = event.email,
            subject = "Confirme seu e-mail no Spendly",
            textBody = """
                |Olá, ${event.name}!
                |
                |Para confirmar seu e-mail no Spendly, abra o link abaixo:
                |$link
                |
                |O link vale por ${properties.emailVerificationTtl.toHours()} horas. Se você não criou uma conta, ignore este e-mail.
                |
            """.trimMargin(),
        )
        try {
            emailSender.send(message)
        } catch (e: RuntimeException) {
            log.warn("Falha ao enviar o e-mail de verificação", e)
        }
    }
}

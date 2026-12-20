package app.spendly.api.sharedaccount.event

import app.spendly.api.config.SharedAccountProperties
import app.spendly.api.email.EmailMessage
import app.spendly.api.email.EmailSender
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Component
import org.springframework.transaction.event.TransactionalEventListener
import org.springframework.web.util.UriComponentsBuilder

private val log = LoggerFactory.getLogger(InvitationEmailListener::class.java)

private val INVITATION_EMAIL_BODY = """
    |Olá!
    |
    |%s convidou você para a conta compartilhada "%s" no Spendly.
    |
    |Para ver o convite e aceitar ou recusar, entre na sua conta pelo link abaixo (se ainda não tem uma, crie com este e-mail):
    |%s
    |
    |O convite vale por %d dias e só pode ser usado uma vez. Nada muda até você aceitar. Se não conhece essa pessoa, ignore este e-mail.
    |
""".trimMargin()

@Component
internal class InvitationEmailListener(
    private val emailSender: EmailSender,
    private val properties: SharedAccountProperties,
) {

    @TransactionalEventListener
    fun on(event: InvitationCreated) {
        val link = UriComponentsBuilder.fromUri(properties.invitationUrl)
            .queryParam("token", event.token)
            .build()
            .toUriString()
        val message = EmailMessage(
            to = event.email,
            subject = "${event.inviterName} convidou você para o Spendly",
            textBody = INVITATION_EMAIL_BODY.format(
                event.inviterName,
                event.accountName,
                link,
                properties.invitationTtl.toDays(),
            ),
        )
        try {
            emailSender.send(message)
        } catch (e: RuntimeException) {
            log.warn("Falha ao enviar o e-mail de convite: {}", e::class.simpleName)
        }
    }
}

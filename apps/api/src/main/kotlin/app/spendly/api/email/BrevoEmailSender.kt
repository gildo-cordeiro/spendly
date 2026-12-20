package app.spendly.api.email

import org.springframework.web.client.RestClient

class BrevoEmailSender(
    private val client: RestClient,
    private val apiKey: String,
    private val senderName: String,
    private val senderEmail: String,
) : EmailSender {

    override fun send(message: EmailMessage) {
        val request = BrevoSendRequest(
            sender = BrevoAddress(senderEmail, senderName),
            to = listOf(BrevoAddress(message.to)),
            subject = message.subject,
            textContent = message.textBody,
        )
        client.post()
            .uri("/v3/smtp/email")
            .header("api-key", apiKey)
            .body(request)
            .retrieve()
            .toBodilessEntity()
    }
}

internal data class BrevoAddress(val email: String, val name: String? = null)

internal data class BrevoSendRequest(
    val sender: BrevoAddress,
    val to: List<BrevoAddress>,
    val subject: String,
    val textContent: String,
)

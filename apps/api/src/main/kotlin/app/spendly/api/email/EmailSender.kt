package app.spendly.api.email

fun interface EmailSender {
    fun send(message: EmailMessage)
}

package app.spendly.api.email

data class EmailMessage(val to: String, val subject: String, val textBody: String)

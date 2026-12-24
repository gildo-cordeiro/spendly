package app.spendly.api.notification.push

data class PushMessage(val title: String, val body: String)

enum class PushResult { SENT, TOKEN_GONE, FAILED }

interface PushSender {

    fun send(token: String, message: PushMessage): PushResult
}

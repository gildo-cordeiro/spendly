package app.spendly.api.notification.push

import com.google.auth.oauth2.GoogleCredentials
import org.slf4j.LoggerFactory
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientResponseException

private val log = LoggerFactory.getLogger(FcmPushSender::class.java)

const val COUPLE_ALERTS_CHANNEL = "couple_alerts"
private const val MESSAGING_SCOPE = "https://www.googleapis.com/auth/firebase.messaging"

class FcmPushSender(
    private val client: RestClient,
    private val projectId: String,
    credentials: GoogleCredentials,
) : PushSender {

    private val credentials: GoogleCredentials = credentials.createScoped(MESSAGING_SCOPE)

    override fun send(token: String, message: PushMessage): PushResult {
        val body = mapOf(
            "message" to mapOf(
                "token" to token,
                "notification" to mapOf("title" to message.title, "body" to message.body),
                "data" to mapOf("type" to "couple_activity"),
                "android" to mapOf(
                    "priority" to "HIGH",
                    "notification" to mapOf("channel_id" to COUPLE_ALERTS_CHANNEL),
                ),
            ),
        )
        return try {
            client.post()
                .uri("/v1/projects/{project}/messages:send", projectId)
                .header(HttpHeaders.AUTHORIZATION, "Bearer ${accessToken()}")
                .contentType(MediaType.APPLICATION_JSON)
                .body(body)
                .retrieve()
                .toBodilessEntity()
            PushResult.SENT
        } catch (e: RestClientResponseException) {
            if (e.statusCode == HttpStatus.NOT_FOUND) {
                PushResult.TOKEN_GONE
            } else {
                log.warn("FCM recusou o aviso: HTTP {}", e.statusCode.value())
                PushResult.FAILED
            }
        } catch (e: RuntimeException) {
            log.warn("Falha ao chamar o FCM: {}", e::class.simpleName)
            PushResult.FAILED
        }
    }

    @Synchronized
    private fun accessToken(): String {
        credentials.refreshIfExpired()
        return checkNotNull(credentials.accessToken) { "FCM sem token de acesso" }.tokenValue
    }
}

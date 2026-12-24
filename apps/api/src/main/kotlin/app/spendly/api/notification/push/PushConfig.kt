package app.spendly.api.notification.push

import com.google.auth.oauth2.GoogleCredentials
import java.net.http.HttpClient
import org.slf4j.LoggerFactory
import org.springframework.boot.context.properties.EnableConfigurationProperties
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.http.client.JdkClientHttpRequestFactory
import org.springframework.web.client.RestClient

private val log = LoggerFactory.getLogger(PushConfig::class.java)

@Configuration(proxyBeanMethods = false)
@EnableConfigurationProperties(FcmProperties::class)
class PushConfig {

    @Bean
    fun pushSender(properties: FcmProperties): PushSender {
        val projectId = properties.projectId
        if (projectId == null) {
            log.warn("FCM_PROJECT_ID não definida: os avisos do casal não serão enviados, só registrados no log.")
            return LoggingPushSender()
        }
        val requestFactory = JdkClientHttpRequestFactory(
            HttpClient.newBuilder().connectTimeout(properties.timeout).build(),
        ).apply { setReadTimeout(properties.timeout) }
        val client = RestClient.builder()
            .baseUrl(properties.baseUrl.toString())
            .requestFactory(requestFactory)
            .build()
        return FcmPushSender(client, projectId, GoogleCredentials.getApplicationDefault())
    }
}

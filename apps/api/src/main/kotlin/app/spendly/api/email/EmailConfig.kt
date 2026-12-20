package app.spendly.api.email

import java.net.http.HttpClient
import org.slf4j.LoggerFactory
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.context.properties.EnableConfigurationProperties
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.http.client.JdkClientHttpRequestFactory
import org.springframework.web.client.RestClient

private val log = LoggerFactory.getLogger(EmailConfig::class.java)

@Configuration(proxyBeanMethods = false)
@EnableConfigurationProperties(BrevoProperties::class)
class EmailConfig {

    @Bean
    fun emailSender(
        properties: BrevoProperties,
        @Value("\${spendly.email.log-body:false}") logBody: Boolean,
    ): EmailSender {
        val apiKey = properties.apiKey
        val senderEmail = properties.senderEmail
        if (apiKey == null || senderEmail == null) {
            log.warn("BREVO_API_KEY não definida: os e-mails não serão enviados, só registrados no log.")
            return LoggingEmailSender(logBody)
        }
        val requestFactory = JdkClientHttpRequestFactory(
            HttpClient.newBuilder().connectTimeout(properties.timeout).build(),
        ).apply { setReadTimeout(properties.timeout) }
        val client = RestClient.builder()
            .baseUrl(properties.baseUrl.toString())
            .requestFactory(requestFactory)
            .build()
        return BrevoEmailSender(client, apiKey, properties.senderName, senderEmail)
    }
}

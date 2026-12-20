package app.spendly.api.email

import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.Test
import org.springframework.http.HttpMethod
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.test.web.client.MockRestServiceServer
import org.springframework.test.web.client.match.MockRestRequestMatchers.content
import org.springframework.test.web.client.match.MockRestRequestMatchers.header
import org.springframework.test.web.client.match.MockRestRequestMatchers.jsonPath
import org.springframework.test.web.client.match.MockRestRequestMatchers.method
import org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo
import org.springframework.test.web.client.response.MockRestResponseCreators.withStatus
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientResponseException

class BrevoEmailSenderTest {

    private val builder = RestClient.builder().baseUrl("https://api.brevo.test")
    private val server = MockRestServiceServer.bindTo(builder).build()
    private val sender = BrevoEmailSender(builder.build(), "chave-secreta", "Spendly", "no-reply@spendly.test")
    private val message = EmailMessage("ana@example.com", "Confirme seu e-mail", "Olá, Ana!")

    @Test
    fun `posts the message to the transactional endpoint with the api key`() {
        server.expect(requestTo("https://api.brevo.test/v3/smtp/email"))
            .andExpect(method(HttpMethod.POST))
            .andExpect(header("api-key", "chave-secreta"))
            .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_JSON))
            .andExpect(jsonPath("$.sender.email").value("no-reply@spendly.test"))
            .andExpect(jsonPath("$.sender.name").value("Spendly"))
            .andExpect(jsonPath("$.to[0].email").value("ana@example.com"))
            .andExpect(jsonPath("$.to[0].name").doesNotExist())
            .andExpect(jsonPath("$.subject").value("Confirme seu e-mail"))
            .andExpect(jsonPath("$.textContent").value("Olá, Ana!"))
            .andRespond(withStatus(HttpStatus.CREATED).contentType(MediaType.APPLICATION_JSON).body("{\"messageId\":\"x\"}"))

        sender.send(message)

        server.verify()
    }

    @Test
    fun `fails when Brevo rejects the request`() {
        server.expect(requestTo("https://api.brevo.test/v3/smtp/email"))
            .andRespond(withStatus(HttpStatus.UNAUTHORIZED))

        assertThatThrownBy { sender.send(message) }.isInstanceOf(RestClientResponseException::class.java)
    }

    @Test
    fun `uses the Brevo sender only when the api key is set`() {
        val config = EmailConfig()
        val logOnly = BrevoProperties(null, null, "Spendly", java.net.URI("https://api.brevo.com"), java.time.Duration.ofSeconds(10))
        val live = BrevoProperties(" k ", "no-reply@spendly.test", "Spendly", java.net.URI("https://api.brevo.com"), java.time.Duration.ofSeconds(10))

        assertThat(config.emailSender(logOnly, false)).isInstanceOf(LoggingEmailSender::class.java)
        assertThat(config.emailSender(live, false)).isInstanceOf(BrevoEmailSender::class.java)
        assertThat(live.apiKey).isEqualTo("k")
    }

    @Test
    fun `requires a sender address when the api key is set`() {
        assertThatThrownBy {
            BrevoProperties("k", " ", "Spendly", java.net.URI("https://api.brevo.com"), java.time.Duration.ofSeconds(10))
        }.isInstanceOf(IllegalArgumentException::class.java).hasMessageContaining("BREVO_SENDER_EMAIL")
    }
}

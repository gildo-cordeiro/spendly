package app.spendly.api.goal

import app.spendly.api.goal.interest.BcbCdiRateSource
import java.math.BigDecimal
import java.time.LocalDate
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.http.HttpMethod
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.test.web.client.MockRestServiceServer
import org.springframework.test.web.client.match.MockRestRequestMatchers.method
import org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo
import org.springframework.test.web.client.response.MockRestResponseCreators.withStatus
import org.springframework.web.client.RestClient

class BcbCdiRateSourceTest {

    private val builder = RestClient.builder().baseUrl("https://bcb.test")
    private val server = MockRestServiceServer.bindTo(builder).build()
    private val source = BcbCdiRateSource(builder.build())
    private val from = LocalDate.of(2026, 12, 1)
    private val to = LocalDate.of(2026, 12, 3)
    private val url =
        "https://bcb.test/dados/serie/bcdata.sgs.12/dados?formato=json&dataInicial=01%2F12%2F2026&dataFinal=03%2F12%2F2026"

    @Test
    fun `converte a taxa percentual diaria em fracao`() {
        server.expect(requestTo(url))
            .andExpect(method(HttpMethod.GET))
            .andRespond(
                withStatus(HttpStatus.OK).contentType(MediaType.APPLICATION_JSON)
                    .body("""[{"data":"01/12/2026","valor":"0.050788"},{"data":"02/12/2026","valor":"0.050788"}]"""),
            )

        val rates = source.fetch(from, to)

        assertThat(rates).containsOnlyKeys(from, from.plusDays(1))
        assertThat(rates!![from]).isEqualByComparingTo(BigDecimal("0.00050788"))
    }

    @Test
    fun `devolve nulo quando o Banco Central falha`() {
        server.expect(requestTo(url)).andRespond(withStatus(HttpStatus.SERVICE_UNAVAILABLE))

        assertThat(source.fetch(from, to)).isNull()
    }
}

package app.spendly.api.auth.ratelimit

import java.time.Duration
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.mock.web.MockHttpServletRequest

class ClientIpResolverTest {

    private fun resolver(secret: String? = null) =
        ClientIpResolver(RateLimitProperties(
            20, Duration.ofMinutes(15), 5, Duration.ofHours(1), 5, Duration.ofHours(1),
            10, Duration.ofHours(1), 600, Duration.ofMinutes(15), secret,
        ))

    private fun request(vararg headers: Pair<String, String>) = MockHttpServletRequest().apply {
        remoteAddr = "10.0.0.1"
        headers.forEach { (name, value) -> addHeader(name, value) }
    }

    @Test
    fun `usa a ultima entrada do X-Forwarded-For, a unica que o Cloud Run escreve`() {
        val ip = resolver().resolve(request("X-Forwarded-For" to "9.9.9.9, 8.8.8.8, 203.0.113.7"))
        assertThat(ip).isEqualTo("203.0.113.7")
    }

    @Test
    fun `sem X-Forwarded-For usa o endereco da conexao`() {
        assertThat(resolver().resolve(request())).isEqualTo("10.0.0.1")
    }

    @Test
    fun `ignora o IP do cliente enviado sem o segredo do proxy`() {
        val ip = resolver("segredo").resolve(
            request("X-Forwarded-For" to "203.0.113.7", "X-Spendly-Client-IP" to "1.2.3.4"),
        )
        assertThat(ip).isEqualTo("203.0.113.7")
    }

    @Test
    fun `ignora o IP do cliente quando o segredo esta errado ou nao foi configurado`() {
        val forged = request(
            "X-Forwarded-For" to "203.0.113.7",
            "X-Spendly-Client-IP" to "1.2.3.4",
            "X-Spendly-Proxy-Secret" to "errado",
        )
        assertThat(resolver("segredo").resolve(forged)).isEqualTo("203.0.113.7")
        assertThat(resolver(null).resolve(forged)).isEqualTo("203.0.113.7")
        assertThat(resolver("").resolve(forged)).isEqualTo("203.0.113.7")
    }

    @Test
    fun `aceita o IP do cliente quando o segredo do proxy confere`() {
        val ip = resolver("segredo").resolve(
            request(
                "X-Forwarded-For" to "104.16.0.1",
                "X-Spendly-Client-IP" to "198.51.100.20",
                "X-Spendly-Proxy-Secret" to "segredo",
            ),
        )
        assertThat(ip).isEqualTo("198.51.100.20")
    }
}

package app.spendly.api.goal.interest

import java.math.BigDecimal
import java.net.http.HttpClient
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import org.slf4j.LoggerFactory
import org.springframework.boot.context.properties.EnableConfigurationProperties
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.http.client.JdkClientHttpRequestFactory
import org.springframework.web.client.RestClient

private val log = LoggerFactory.getLogger(CdiRateSource::class.java)
private val BCB_DATE = DateTimeFormatter.ofPattern("dd/MM/yyyy")
private const val CDI_DAILY_SERIES = 12
private const val PERCENT = 100

fun interface CdiRateSource {
    fun fetch(from: LocalDate, to: LocalDate): Map<LocalDate, BigDecimal>
}

class BcbCdiRateSource(private val client: RestClient) : CdiRateSource {

    private data class Point(val data: String, val valor: String)

    override fun fetch(from: LocalDate, to: LocalDate): Map<LocalDate, BigDecimal> =
        try {
            client.get()
                .uri(
                    "/dados/serie/bcdata.sgs.{series}/dados?formato=json&dataInicial={from}&dataFinal={to}",
                    CDI_DAILY_SERIES,
                    from.format(BCB_DATE),
                    to.format(BCB_DATE),
                )
                .retrieve()
                .body(Array<Point>::class.java)
                .orEmpty()
                .associate { LocalDate.parse(it.data, BCB_DATE) to BigDecimal(it.valor).divide(BigDecimal(PERCENT)) }
        } catch (e: RuntimeException) {
            log.warn("Não foi possível consultar o CDI no Banco Central: {}", e.message)
            emptyMap()
        }
}

@Configuration(proxyBeanMethods = false)
@EnableConfigurationProperties(CdiRateProperties::class)
class CdiRateConfig {

    @Bean
    fun cdiRateSource(properties: CdiRateProperties): CdiRateSource {
        val requestFactory = JdkClientHttpRequestFactory(
            HttpClient.newBuilder().connectTimeout(properties.timeout).build(),
        ).apply { setReadTimeout(properties.timeout) }
        return BcbCdiRateSource(
            RestClient.builder().baseUrl(properties.baseUrl.toString()).requestFactory(requestFactory).build(),
        )
    }
}

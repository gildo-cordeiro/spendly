package app.spendly.api.job

import app.spendly.api.config.UserTimeZone
import io.swagger.v3.oas.annotations.Hidden
import java.nio.charset.StandardCharsets
import java.security.MessageDigest
import java.time.YearMonth
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestHeader
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController
import org.springframework.web.server.ResponseStatusException

private const val TOKEN_HEADER = "X-Job-Token"

@Hidden
@RestController
@RequestMapping("/internal/jobs")
class JobController(private val properties: JobProperties, private val reserveYield: ReserveYieldJob) {

    @PostMapping("/reserve-yield", produces = [MediaType.APPLICATION_JSON_VALUE])
    fun reserveYield(
        @RequestHeader(TOKEN_HEADER, required = false) token: String?,
        @RequestParam(required = false) month: YearMonth?,
    ): ReserveYieldJobResult {
        val expected = properties.token?.takeIf { it.isNotBlank() }
            ?: throw ResponseStatusException(HttpStatus.NOT_FOUND)
        val sent = token.orEmpty().toByteArray(StandardCharsets.UTF_8)
        if (!MessageDigest.isEqual(sent, expected.toByteArray(StandardCharsets.UTF_8))) {
            throw ResponseStatusException(HttpStatus.UNAUTHORIZED)
        }
        val target = month ?: YearMonth.now(UserTimeZone.zone).minusMonths(1)
        if (!target.isBefore(YearMonth.now(UserTimeZone.zone))) throw ResponseStatusException(HttpStatus.BAD_REQUEST)
        return reserveYield.run(target)
    }
}

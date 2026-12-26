package app.spendly.api.job

import app.spendly.api.config.UserTimeZone
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import io.swagger.v3.oas.annotations.Hidden
import java.time.YearMonth
import org.springframework.http.HttpHeaders
import org.springframework.http.MediaType
import org.springframework.stereotype.Controller
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestHeader
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.ResponseBody

private const val BEARER = "Bearer "

@Hidden
@Controller
@RequestMapping("/internal/jobs")
class JobController(private val authorizer: JobAuthorizer, private val reserveYield: ReserveYieldJob) {

    @ResponseBody
    @PostMapping("/reserve-yield", produces = [MediaType.APPLICATION_JSON_VALUE])
    fun reserveYield(
        @RequestHeader(HttpHeaders.AUTHORIZATION, required = false) authorization: String?,
        @RequestParam(required = false) month: YearMonth?,
    ): ReserveYieldJobResult {
        if (!authorizer.isAllowed(authorization?.removePrefix(BEARER))) throw ApiException(ErrorCode.UNAUTHORIZED)
        val target = month ?: YearMonth.now(UserTimeZone.zone).minusMonths(1)
        if (!target.isBefore(YearMonth.now(UserTimeZone.zone))) throw ApiException(ErrorCode.BAD_REQUEST)
        return reserveYield.run(target).also { if (it.failed > 0) throw ApiException(ErrorCode.INTERNAL_ERROR) }
    }
}

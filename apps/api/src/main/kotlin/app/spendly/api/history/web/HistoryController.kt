package app.spendly.api.history.web

import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.ProfileResolver
import app.spendly.api.history.service.HistoryService
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import java.time.YearMonth
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/history")
@Tag(name = "history")
@SecurityRequirement(name = "bearerAuth")
internal class HistoryController(
    private val history: HistoryService,
    private val profiles: ProfileResolver,
    private val generation: FixedGeneration,
) {

    @GetMapping(path = ["/months"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listMonthlyHistory",
        summary = "Série mensal de despesas, receitas e saldo para um intervalo de meses",
        description = "Um item por mês do intervalo, em ordem cronológica, inclusive meses sem movimento. " +
            "Despesas são as parcelas que vencem no mês, do perfil ativo; receitas entram pelo mês de " +
            "referência, só no perfil pessoal e com o controle de receitas ligado. O intervalo tem no máximo 24 meses " +
            "(INVALID_PERIOD).",
    )
    fun months(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam from: YearMonth,
        @RequestParam to: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): List<MonthPointResponse> {
        val owner = profiles.resolve(jwt.userId, profile)
        generation.ensureGenerated(owner, to)
        return history.series(owner, from, to).map(MonthPointResponse::from)
    }

    @GetMapping(path = ["/months/{month}/distribution"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "getMonthDistribution",
        summary = "Distribuição do mês por forma de pagamento e por categoria",
        description = "Considera só as parcelas que vencem no mês, do perfil ativo.",
    )
    fun distribution(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable month: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): MonthDistributionResponse {
        val owner = profiles.resolve(jwt.userId, profile)
        generation.ensureGenerated(owner, month)
        return MonthDistributionResponse.from(history.distribution(owner, month))
    }
}

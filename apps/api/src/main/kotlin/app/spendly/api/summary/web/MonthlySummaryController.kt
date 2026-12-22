package app.spendly.api.summary.web

import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.web.ActiveOwnership
import app.spendly.api.summary.service.MonthlySummaryService
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import java.time.YearMonth
import org.springframework.http.MediaType
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/summaries")
@Tag(name = "summaries")
@SecurityRequirement(name = "bearerAuth")
internal class MonthlySummaryController(
    private val summaries: MonthlySummaryService,
    private val generation: FixedGeneration,
) {

    @GetMapping(path = ["/{month}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "getMonthlySummary",
        summary = "Resumo do mês: total, pago e pendente, categorias, grupos 50/30/20 e próximas parcelas",
        description = "Considera só as parcelas que vencem no mês, das despesas do perfil ativo (pessoal ou casal). " +
            "Serve para qualquer mês, passado ou futuro. Receita e orçamento só existem no perfil pessoal por " +
            "enquanto, e vêm nulos no do casal.",
    )
    fun get(
        @ActiveOwnership owner: Ownership,
        @PathVariable month: YearMonth,
    ): MonthlySummaryResponse {
        generation.ensureGenerated(owner, month)
        return MonthlySummaryResponse.from(summaries.summarize(owner, month))
    }
}

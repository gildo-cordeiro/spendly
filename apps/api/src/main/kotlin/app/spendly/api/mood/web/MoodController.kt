package app.spendly.api.mood.web

import app.spendly.api.mood.service.MoodService
import app.spendly.api.recurring.service.FixedGeneration
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.ProfileResolver
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import java.time.YearMonth
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/mood")
@Tag(name = "mood")
@SecurityRequirement(name = "bearerAuth")
internal class MoodController(
    private val mood: MoodService,
    private val profiles: ProfileResolver,
    private val generation: FixedGeneration,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "getMood",
        summary = "Humor financeiro do mascote no mês, com os motivos",
        description = "Calculado só com os dados do perfil pedido: o humor pessoal não considera os registros do " +
            "casal e o do casal não considera os pessoais. Usa orçamento, plano 50/30/20, receitas (se o " +
            "controle estiver ligado); os limites vêm em `criteria`.",
    )
    fun get(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam month: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): MoodResponse {
        val owner = profiles.resolve(jwt.userId, profile)
        generation.ensureGenerated(owner, month)
        return MoodResponse.from(mood.assess(owner, month), profile)
    }
}

package app.spendly.api.user.web

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.user.domain.User
import app.spendly.api.user.repository.UserRepository
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.media.Schema
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import jakarta.validation.constraints.NotNull
import java.time.Instant
import org.springframework.data.repository.findByIdOrNull
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.transaction.annotation.Transactional
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController

@Schema(name = "Preferences")
data class PreferencesResponse(
    @field:Schema(description = "Quando ligado, o resumo mensal traz as receitas do mês")
    val incomeTrackingEnabled: Boolean,
)

data class PreferencesRequest(@field:NotNull val incomeTrackingEnabled: Boolean?)

@RestController
@RequestMapping("/account/preferences")
@Tag(name = "account")
@SecurityRequirement(name = "bearerAuth")
internal class PreferencesController(private val users: UserRepository) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Transactional(readOnly = true)
    @Operation(operationId = "getPreferences", summary = "Devolve as preferências do usuário logado")
    fun get(@AuthenticationPrincipal jwt: Jwt): PreferencesResponse =
        PreferencesResponse(find(jwt).incomeTrackingEnabled)

    @PutMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Transactional
    @Operation(operationId = "updatePreferences", summary = "Altera as preferências do usuário logado")
    fun update(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: PreferencesRequest): PreferencesResponse {
        val user = find(jwt)
        user.changeIncomeTracking(request.incomeTrackingEnabled!!, Instant.now())
        return PreferencesResponse(user.incomeTrackingEnabled)
    }

    private fun find(jwt: Jwt): User = users.findByIdOrNull(jwt.userId) ?: throw ApiException(ErrorCode.UNAUTHORIZED)
}

package app.spendly.api.user.web

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.user.domain.Mascot
import app.spendly.api.user.domain.MascotCharacter
import app.spendly.api.user.domain.MascotColor
import app.spendly.api.user.domain.User
import app.spendly.api.user.service.UserAccountService
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.media.Schema
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Pattern
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController

@Schema(name = "MascotPreference")
data class MascotPreferenceResponse(
    @field:Schema(description = "Personagem escolhido")
    val character: MascotCharacter,
    @field:Schema(description = "Cor da pelagem, em HEX", example = "#7058C8")
    val color: String,
)

@Schema(name = "Preferences")
data class PreferencesResponse(
    @field:Schema(description = "Mascote do usuário; ausente até a primeira escolha")
    val mascot: MascotPreferenceResponse?,
)

data class MascotPreferenceRequest(
    @field:NotNull val character: MascotCharacter?,
    @field:NotBlank
    @field:Pattern(regexp = "^#[0-9A-Fa-f]{6}$", message = "deve ser um HEX no formato #RRGGBB")
    @field:Schema(description = "Uma das cores oficiais: #7058C8, #A99AE8, #5487CC, #70C6A5, #F4C56E ou #EF858C")
    val color: String?,
)

data class PreferencesRequest(
    @field:Valid val mascot: MascotPreferenceRequest? = null,
)

private fun User.toPreferences() = PreferencesResponse(
    mascot = mascot?.let { MascotPreferenceResponse(it.character, it.color.hex) },
)

@RestController
@RequestMapping("/account/preferences")
@Tag(name = "account")
@SecurityRequirement(name = "bearerAuth")
internal class PreferencesController(private val accounts: UserAccountService) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getPreferences", summary = "Devolve as preferências do usuário logado")
    fun get(@AuthenticationPrincipal jwt: Jwt): PreferencesResponse = accounts.find(jwt.userId).toPreferences()

    @PutMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updatePreferences", summary = "Altera as preferências do usuário logado")
    fun update(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: PreferencesRequest): PreferencesResponse {
        if (request.mascot == null) {
            throw ApiException(ErrorCode.VALIDATION_FAILED, "Envie ao menos uma preferência.")
        }
        return accounts.changeMascot(jwt.userId, request.mascot.toMascot()).toPreferences()
    }

    private fun MascotPreferenceRequest.toMascot(): Mascot {
        val chosen = MascotColor.fromHex(color!!)
            ?: throw ApiException(ErrorCode.VALIDATION_FAILED, "Cor fora das opções oficiais do Spendly.")
        return Mascot(character!!, chosen)
    }
}

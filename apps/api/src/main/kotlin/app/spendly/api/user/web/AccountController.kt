package app.spendly.api.user.web

import app.spendly.api.auth.service.PasswordChangeService
import app.spendly.api.auth.web.Password
import app.spendly.api.auth.token.SESSION_CLAIM
import app.spendly.api.user.service.UserAccountService
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.media.Schema
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Size
import java.util.UUID
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PatchMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController

data class UpdateAccountRequest(@field:NotBlank @field:Size(max = 100) val name: String?)

data class ChangePasswordRequest(
    @field:NotBlank @field:Size(max = 200) @field:Schema(format = "password") val currentPassword: String?,
    @field:NotNull @field:Password @field:Schema(format = "password", minLength = 8, maxLength = 72)
    val newPassword: String?,
) {
    override fun toString() = "ChangePasswordRequest[]"
}

@RestController
@RequestMapping("/account")
@Tag(name = "account")
@SecurityRequirement(name = "bearerAuth")
internal class AccountController(
    private val accounts: UserAccountService,
    private val passwords: PasswordChangeService,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getAccount", summary = "Devolve o usuário logado")
    fun account(@AuthenticationPrincipal jwt: Jwt): UserResponse = UserResponse.from(accounts.find(jwt.userId))

    @PatchMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updateAccount", summary = "Edita o nome do usuário logado")
    fun update(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: UpdateAccountRequest): UserResponse =
        UserResponse.from(accounts.rename(jwt.userId, request.name!!))

    @PutMapping("/password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "changePassword",
        summary = "Troca a senha do usuário logado",
        description = "Exige a senha atual. Encerra as sessões dos outros aparelhos; a deste continua. " +
            "Sem sessão no token (conector), encerra todas.",
    )
    fun changePassword(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: ChangePasswordRequest) {
        val sessionId = jwt.getClaimAsString(SESSION_CLAIM)?.let(UUID::fromString)
        passwords.change(jwt.userId, sessionId, request.currentPassword!!, request.newPassword!!)
    }
}

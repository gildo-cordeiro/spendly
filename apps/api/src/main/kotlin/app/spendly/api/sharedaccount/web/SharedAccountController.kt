package app.spendly.api.sharedaccount.web

import app.spendly.api.sharedaccount.service.SharedAccountService
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/shared-account")
@Tag(name = "shared-account")
@SecurityRequirement(name = "bearerAuth")
internal class SharedAccountController(private val sharedAccounts: SharedAccountService) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "getSharedAccount",
        summary = "Devolve a conta compartilhada do usuário logado",
        description = "Responde NOT_FOUND quando o usuário não participa de nenhuma conta compartilhada.",
    )
    fun get(@AuthenticationPrincipal jwt: Jwt): SharedAccountResponse =
        SharedAccountResponse.from(sharedAccounts.find(jwt.userId))

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "createSharedAccount",
        summary = "Cria a conta compartilhada",
        description = "Cada usuário participa de no máximo uma conta. Se já participa, responde ALREADY_IN_SHARED_ACCOUNT.",
    )
    fun create(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: SharedAccountRequest): SharedAccountResponse =
        SharedAccountResponse.from(sharedAccounts.create(jwt.userId, request.name!!.trim()))

    @DeleteMapping("/membership")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "leaveSharedAccount",
        summary = "Sai da conta compartilhada",
        description = "Qualquer integrante pode sair quando quiser. Perde o acesso à conta, mantém os registros " +
            "pessoais, e os registros da conta ficam com quem permanece. Convites pendentes feitos por quem sai " +
            "são cancelados. Sem conta, responde NOT_FOUND.",
    )
    fun leave(@AuthenticationPrincipal jwt: Jwt) {
        sharedAccounts.leave(jwt.userId)
    }
}

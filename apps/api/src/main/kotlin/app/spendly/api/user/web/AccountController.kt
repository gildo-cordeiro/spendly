package app.spendly.api.user.web

import app.spendly.api.user.service.UserAccountService
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/account")
@Tag(name = "account")
@SecurityRequirement(name = "bearerAuth")
internal class AccountController(private val accounts: UserAccountService) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getAccount", summary = "Devolve o usuário logado")
    fun account(@AuthenticationPrincipal jwt: Jwt): UserResponse = UserResponse.from(accounts.find(jwt.userId))
}

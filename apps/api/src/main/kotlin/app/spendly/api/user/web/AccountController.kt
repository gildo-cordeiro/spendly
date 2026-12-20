package app.spendly.api.user.web

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.user.repository.UserRepository
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import org.springframework.data.repository.findByIdOrNull
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.transaction.annotation.Transactional
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/account")
@Tag(name = "account")
@SecurityRequirement(name = "bearerAuth")
internal class AccountController(private val users: UserRepository) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Transactional(readOnly = true)
    @Operation(operationId = "getAccount", summary = "Devolve o usuário logado")
    fun account(@AuthenticationPrincipal jwt: Jwt): UserResponse =
        users.findByIdOrNull(jwt.userId)?.let(UserResponse::from)
            ?: throw ApiException(ErrorCode.UNAUTHORIZED)
}

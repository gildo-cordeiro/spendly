package app.spendly.api.balance.web

import app.spendly.api.balance.service.AccountBalanceService
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.web.ActiveOwnership
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import org.springframework.http.MediaType
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/account-balance")
@Tag(name = "account-balance")
@SecurityRequirement(name = "bearerAuth")
internal class AccountBalanceController(private val balance: AccountBalanceService) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getAccountBalance", summary = "Diz se o ponto de partida do saldo da conta já foi informado")
    fun get(@ActiveOwnership owner: Ownership): AccountBalanceResponse = AccountBalanceResponse.from(balance.state(owner))

    @PutMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "startAccountBalance",
        summary = "Informa o saldo da conta hoje, o ponto de partida; daí em diante o saldo é calculado pelos lançamentos",
    )
    fun start(
        @ActiveOwnership owner: Ownership,
        @Valid @RequestBody request: StartAccountBalanceRequest,
    ): AccountBalanceResponse =
        AccountBalanceResponse.from(balance.start(owner, request.balanceCents, request.receivedIncomeIds))
}

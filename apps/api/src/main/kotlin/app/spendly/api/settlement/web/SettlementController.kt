package app.spendly.api.settlement.web

import app.spendly.api.settlement.service.SettlementService
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.time.YearMonth
import java.util.UUID
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/shared-account/settlement")
@Tag(name = "settlement")
@SecurityRequirement(name = "bearerAuth")
internal class SettlementController(private val settlements: SettlementService) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "getSettlement",
        summary = "Devolve o acerto de contas do casal no mês",
        description = "Soma o que cada integrante pagou nas despesas do casal que vencem no mês, divide pela regra em " +
            "vigor e desconta os acertos já registrados para o mês. Sem conta compartilhada, responde NOT_FOUND.",
    )
    fun get(@AuthenticationPrincipal jwt: Jwt, @RequestParam month: YearMonth): SettlementResponse =
        SettlementResponse.from(settlements.get(jwt.userId, month))

    @PutMapping("/settings", consumes = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "updateSettlementSettings",
        summary = "Liga ou desliga o acerto e define a regra de divisão",
        description = "Qualquer integrante pode alterar. Com split, grava a regra a partir de effectiveFrom, sem mexer " +
            "nas regras de meses anteriores.",
    )
    fun configure(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: SettlementSettingsRequest) {
        settlements.configure(jwt.userId, request.enabled!!, request.split?.toChoice())
    }

    @PostMapping("/payments", consumes = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "createSettlementPayment",
        summary = "Registra um acerto entre os dois do casal",
        description = "O pagamento abate o saldo do mês informado. payerId precisa ser integrante (INVALID_PAYER).",
    )
    fun addPayment(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: SettlementPaymentRequest) {
        settlements.addPayment(
            jwt.userId,
            request.payerId!!,
            request.amountCents!!,
            request.month!!,
            request.settledOn!!,
            request.note,
        )
    }

    @DeleteMapping("/payments/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "deleteSettlementPayment", summary = "Remove um acerto registrado")
    fun deletePayment(@AuthenticationPrincipal jwt: Jwt, @PathVariable id: UUID) {
        settlements.deletePayment(jwt.userId, id)
    }
}

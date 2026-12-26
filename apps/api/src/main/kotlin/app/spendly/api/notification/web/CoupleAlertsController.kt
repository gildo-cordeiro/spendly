package app.spendly.api.notification.web

import app.spendly.api.notification.domain.CoupleAlertPreferences
import app.spendly.api.notification.service.DeviceAlertService
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.media.Schema
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Size
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController

data class DeviceTokenRequest(
    @field:NotBlank
    @field:Size(max = 4096)
    @field:Schema(description = "Token de registro do aparelho no FCM")
    val token: String?,
) {

    override fun toString() = "DeviceTokenRequest[token=***]"
}

@Schema(name = "CoupleAlerts")
data class CoupleAlertsResponse(
    @field:Schema(description = "Liga ou desliga todos os avisos do casal neste usuário")
    val enabled: Boolean,
    @field:Schema(description = "Avisar quando o par lançar uma despesa no Casal")
    val expenses: Boolean,
    @field:Schema(description = "Avisar quando o par lançar uma receita no Casal")
    val incomes: Boolean,
    @field:Schema(description = "Avisar quando o par marcar uma fatura do Casal como paga")
    val invoices: Boolean,
    @field:Schema(description = "Mostrar o valor no texto do aviso")
    val showAmount: Boolean,
    @field:Schema(description = "Avisar quando uma categoria com limite chegar a 80% ou estourar")
    val categoryLimits: Boolean,
    @field:Schema(description = "Avisar quando o rendimento mensal da reserva for lançado")
    val reserveYield: Boolean,
)

data class CoupleAlertsRequest(
    @field:NotNull val enabled: Boolean?,
    @field:NotNull val expenses: Boolean?,
    @field:NotNull val incomes: Boolean?,
    @field:NotNull val invoices: Boolean?,
    @field:NotNull val showAmount: Boolean?,
    val categoryLimits: Boolean? = null,
    val reserveYield: Boolean? = null,
)

private fun CoupleAlertPreferences.toResponse() =
    CoupleAlertsResponse(enabled, expenses, incomes, invoices, showAmount, categoryLimits, reserveYield)

@RestController
@RequestMapping("/account")
@Tag(name = "account")
@SecurityRequirement(name = "bearerAuth")
internal class CoupleAlertsController(private val alerts: DeviceAlertService) {

    @PutMapping("/devices", consumes = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "registerDevice",
        summary = "Registra o aparelho para receber avisos do casal",
        description = "Um token pertence a um só usuário: registrar de novo troca o dono.",
    )
    fun register(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: DeviceTokenRequest) {
        alerts.register(jwt.userId, request.token!!)
    }

    @DeleteMapping("/devices", consumes = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "unregisterDevice", summary = "Remove o aparelho dos avisos do casal")
    fun unregister(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: DeviceTokenRequest) {
        alerts.unregister(jwt.userId, request.token!!)
    }

    @GetMapping("/couple-alerts", produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getCoupleAlerts", summary = "Devolve as preferências dos avisos do casal")
    fun get(@AuthenticationPrincipal jwt: Jwt): CoupleAlertsResponse = alerts.preferences(jwt.userId).toResponse()

    @PutMapping("/couple-alerts", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updateCoupleAlerts", summary = "Altera as preferências dos avisos do casal")
    fun update(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: CoupleAlertsRequest): CoupleAlertsResponse {
        val current = alerts.preferences(jwt.userId)
        return alerts.change(
            jwt.userId,
            CoupleAlertPreferences(
                enabled = request.enabled!!,
                expenses = request.expenses!!,
                incomes = request.incomes!!,
                invoices = request.invoices!!,
                showAmount = request.showAmount!!,
                categoryLimits = request.categoryLimits ?: current.categoryLimits,
                reserveYield = request.reserveYield ?: current.reserveYield,
            ),
        ).toResponse()
    }
}

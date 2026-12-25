package app.spendly.api.installment.web

import app.spendly.api.installment.service.InstallmentScheduleService
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.web.ActiveOwnership
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.Parameter
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import java.time.YearMonth
import org.springframework.http.MediaType
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/installments")
@Tag(name = "installments")
@SecurityRequirement(name = "bearerAuth")
internal class InstallmentScheduleController(private val schedules: InstallmentScheduleService) {

    @GetMapping(path = ["/schedule"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "getInstallmentSchedule",
        summary = "Parcelas por mês: quanto vence em cada mês e quando cada compra parcelada acaba",
        description = "Considera as compras parceladas do perfil ativo que ainda têm parcela pendente a partir do mês inicial; " +
            "compras já quitadas ficam de fora. Sem `months`, vai até o mês da última parcela.",
    )
    fun schedule(
        @ActiveOwnership owner: Ownership,
        @Parameter(description = "Mês inicial; padrão é o mês atual") @RequestParam(required = false) from: YearMonth?,
        @Parameter(description = "Quantidade de meses de 1 a 60; ausente significa até a última parcela")
        @RequestParam(required = false) months: Int?,
    ): InstallmentScheduleResponse =
        InstallmentScheduleResponse.from(schedules.schedule(owner, from, months))
}

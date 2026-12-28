package app.spendly.api.balance.web

import app.spendly.api.balance.service.SalaryDaysService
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
@RequestMapping("/salary-days")
@Tag(name = "salary-days")
@SecurityRequirement(name = "bearerAuth")
internal class SalaryDaysController(private val salaryDays: SalaryDaysService) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getSalaryDays", summary = "Dias do mês em que o salário cai, com sugestões das receitas fixas")
    fun get(@ActiveOwnership owner: Ownership): SalaryDaysResponse = SalaryDaysResponse.from(salaryDays.state(owner))

    @PutMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "setSalaryDays", summary = "Define os dias do mês em que o salário cai")
    fun set(
        @ActiveOwnership owner: Ownership,
        @Valid @RequestBody request: SetSalaryDaysRequest,
    ): SalaryDaysResponse = SalaryDaysResponse.from(salaryDays.replace(owner, request.days))
}

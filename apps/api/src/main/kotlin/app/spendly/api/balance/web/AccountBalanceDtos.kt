package app.spendly.api.balance.web

import app.spendly.api.balance.service.AccountBalanceState
import app.spendly.api.income.domain.Income
import io.swagger.v3.oas.annotations.media.Schema
import java.time.LocalDate
import java.util.UUID

@Schema(name = "StartAccountBalanceRequest")
data class StartAccountBalanceRequest(
    @field:Schema(description = "Saldo da conta hoje, em centavos") val balanceCents: Long,
    @field:Schema(description = "Receitas com data futura que já caíram e portanto já estão no saldo informado")
    val receivedIncomeIds: Set<UUID> = emptySet(),
)

@Schema(name = "PendingIncome", description = "Receita com data futura que ainda não foi marcada como recebida")
data class PendingIncomeResponse(
    val id: UUID,
    val description: String,
    @field:Schema(description = "Valor em centavos") val amountCents: Long,
    val date: LocalDate,
) {
    companion object {
        fun from(income: Income) = PendingIncomeResponse(income.id, income.description, income.amountCents, income.date)
    }
}

@Schema(name = "AccountBalance")
data class AccountBalanceResponse(
    @field:Schema(description = "Se o ponto de partida do saldo da conta já foi informado") val configured: Boolean,
    @field:Schema(description = "Receitas com data futura ainda não recebidas, para o usuário dizer quais já caíram")
    val futureIncomes: List<PendingIncomeResponse>,
) {
    companion object {
        fun from(state: AccountBalanceState) =
            AccountBalanceResponse(state.configured, state.futureIncomes.map(PendingIncomeResponse::from))
    }
}

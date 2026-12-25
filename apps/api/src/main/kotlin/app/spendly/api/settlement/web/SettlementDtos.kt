package app.spendly.api.settlement.web

import app.spendly.api.settlement.domain.SplitMode
import app.spendly.api.settlement.service.Settlement
import app.spendly.api.settlement.service.SettlementExpense
import app.spendly.api.settlement.service.SettlementMember
import app.spendly.api.settlement.service.SettlementPaymentView
import app.spendly.api.settlement.service.SettlementPerson
import app.spendly.api.settlement.service.SettlementRuleView
import app.spendly.api.settlement.service.SplitChoice
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.Valid
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.Min
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Positive
import jakarta.validation.constraints.Size
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

private const val MAX_AMOUNT_CENTS = 100_000_000_000L
private const val MONTH_PATTERN = "^\\d{4}-\\d{2}$"

@Schema(name = "SettlementPerson")
data class SettlementPersonResponse(val id: UUID, val name: String) {
    companion object {
        fun from(person: SettlementPerson) = SettlementPersonResponse(person.userId, person.name)
    }
}

@Schema(name = "SettlementRule", description = "Regra de divisão em vigor no mês consultado")
data class SettlementRuleResponse(
    val mode: SplitMode,
    @field:Schema(description = "Mês (AAAA-MM) em que a regra passou a valer; ausente quando vale a divisão padrão 50/50", type = "string", example = "2027-01")
    val effectiveFrom: YearMonth?,
    @field:Schema(description = "Só em CUSTOM: integrante que recebe a porcentagem informada")
    val customUserId: UUID?,
    @field:Schema(description = "Só em CUSTOM: porcentagem de customUserId em pontos-base (6000 = 60%); o outro fica com o resto")
    val customBasisPoints: Int?,
) {
    companion object {
        fun from(rule: SettlementRuleView) = SettlementRuleResponse(rule.mode, rule.effectiveFrom, rule.customUserId, rule.customBasisPoints)
    }
}

@Schema(name = "SettlementMember")
data class SettlementMemberResponse(
    val person: SettlementPersonResponse,
    @field:Schema(description = "Quanto pagou das despesas do casal no mês, em centavos") val paidCents: Long,
    @field:Schema(description = "Parte dele na divisão, em pontos-base") val shareBasisPoints: Int,
    @field:Schema(description = "Parte dele no total do mês, em centavos") val shareCents: Long,
    @field:Schema(description = "Acertos do mês: positivo quando entregou dinheiro ao outro, negativo quando recebeu")
    val settledCents: Long,
    @field:Schema(description = "Saldo do mês já com os acertos: positivo a receber, negativo a pagar") val balanceCents: Long,
) {
    companion object {
        fun from(member: SettlementMember) = SettlementMemberResponse(
            SettlementPersonResponse.from(member.person),
            member.paidCents,
            member.shareBasisPoints,
            member.shareCents,
            member.settledCents,
            member.balanceCents,
        )
    }
}

@Schema(name = "SettlementExpense", description = "Despesa do casal com a parcela que vence no mês")
data class SettlementExpenseResponse(
    val expenseId: UUID,
    val date: LocalDate,
    val description: String,
    val categoryName: String,
    @field:Schema(description = "Valor da parcela do mês em centavos") val amountCents: Long,
    val paidBy: SettlementPersonResponse,
) {
    companion object {
        fun from(item: SettlementExpense) = SettlementExpenseResponse(
            item.expenseId,
            item.date,
            item.description,
            item.categoryName,
            item.amountCents,
            SettlementPersonResponse.from(item.paidBy),
        )
    }
}

@Schema(name = "SettlementPayment")
data class SettlementPaymentResponse(
    val id: UUID,
    val payer: SettlementPersonResponse,
    val receiver: SettlementPersonResponse,
    val amountCents: Long,
    @field:Schema(description = "Mês (AAAA-MM) que o acerto quita", type = "string", example = "2026-12") val month: YearMonth,
    val settledOn: LocalDate,
    val note: String?,
) {
    companion object {
        fun from(payment: SettlementPaymentView) = SettlementPaymentResponse(
            payment.id,
            SettlementPersonResponse.from(payment.payer),
            SettlementPersonResponse.from(payment.receiver),
            payment.amountCents,
            payment.month,
            payment.settledOn,
            payment.note,
        )
    }
}

@Schema(name = "Settlement", description = "Acerto de contas do casal em um mês")
data class SettlementResponse(
    @field:Schema(type = "string", example = "2026-12") val month: YearMonth,
    @field:Schema(description = "Falso quando o casal desligou o acerto; nesse caso members e expenses vêm vazios")
    val enabled: Boolean,
    val rule: SettlementRuleResponse,
    @field:Schema(description = "Os dois integrantes com o saldo de cada um; vazio com o acerto desligado ou com só um integrante")
    val members: List<SettlementMemberResponse>,
    @field:Schema(description = "Total das despesas do casal no mês, em centavos") val totalCents: Long,
    @field:Schema(description = "Quanto o devedor ainda deve ao credor, em centavos; zero quando está tudo acertado")
    val owedCents: Long,
    val debtor: SettlementPersonResponse?,
    val creditor: SettlementPersonResponse?,
    val expenses: List<SettlementExpenseResponse>,
    @field:Schema(description = "Acertos registrados, do mais recente ao mais antigo, de todos os meses") val payments: List<SettlementPaymentResponse>,
    @field:Schema(description = "Integrantes atuais da conta compartilhada") val people: List<SettlementPersonResponse>,
) {
    companion object {
        fun from(settlement: Settlement) = SettlementResponse(
            settlement.month,
            settlement.enabled,
            SettlementRuleResponse.from(settlement.rule),
            settlement.members.map(SettlementMemberResponse::from),
            settlement.totalCents,
            settlement.owedCents,
            settlement.debtor?.let(SettlementPersonResponse::from),
            settlement.creditor?.let(SettlementPersonResponse::from),
            settlement.expenses.map(SettlementExpenseResponse::from),
            settlement.payments.map(SettlementPaymentResponse::from),
            settlement.peopleInAccount.map(SettlementPersonResponse::from),
        )
    }
}

data class SettlementSplitRequest(
    @field:NotNull val mode: SplitMode?,
    @field:Schema(description = "Só em CUSTOM: integrante que recebe a porcentagem de customBasisPoints (VALIDATION_FAILED se não for integrante)")
    val customUserId: UUID? = null,
    @field:Min(1) @field:Max(9999)
    @field:Schema(description = "Só em CUSTOM: porcentagem de customUserId em pontos-base, de 1 a 9999 (6000 = 60%)")
    val customBasisPoints: Int? = null,
    @field:NotNull
    @field:Schema(
        description = "Mês (AAAA-MM) em que a regra passa a valer. Os meses anteriores mantêm a regra que tinham; " +
            "um mês passado recalcula o saldo daquele mês.",
        type = "string",
        pattern = MONTH_PATTERN,
        example = "2027-01",
    )
    val effectiveFrom: YearMonth?,
) {
    fun toChoice() = SplitChoice(mode!!, customUserId, customBasisPoints, effectiveFrom!!)
}

data class SettlementSettingsRequest(
    @field:NotNull @field:Schema(description = "Liga ou desliga o acerto de contas do casal; desligar não apaga nada") val enabled: Boolean?,
    @field:Valid @field:Schema(description = "Nova regra de divisão; ausente mantém as regras atuais") val split: SettlementSplitRequest? = null,
)

data class SettlementPaymentRequest(
    @field:NotNull @field:Schema(description = "Integrante que entregou o dinheiro; o outro é quem recebeu") val payerId: UUID?,
    @field:NotNull @field:Positive @field:Max(MAX_AMOUNT_CENTS) val amountCents: Long?,
    @field:NotNull
    @field:Schema(description = "Mês (AAAA-MM) que o acerto quita", type = "string", pattern = MONTH_PATTERN, example = "2026-12")
    val month: YearMonth?,
    @field:NotNull val settledOn: LocalDate?,
    @field:Size(max = 200) val note: String? = null,
)

package app.spendly.api.income.web

import app.spendly.api.income.domain.Income
import app.spendly.api.income.domain.IncomeDetails
import app.spendly.api.recurring.domain.RecurringScope
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.Max
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Positive
import jakarta.validation.constraints.Size
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

private const val MAX_AMOUNT_CENTS = 100_000_000_000L

data class IncomeRequest(
    @field:NotBlank @field:Size(max = 120) val description: String?,
    @field:NotNull @field:Positive @field:Max(MAX_AMOUNT_CENTS)
    @field:Schema(description = "Valor da receita em centavos", example = "500000")
    val amountCents: Long?,
    @field:NotNull @field:Schema(description = "Data em que a receita entrou") val date: LocalDate?,
    @field:Schema(description = "Mês do orçamento a que a receita pertence; sem ele, vale o mês da data")
    val referenceMonth: YearMonth?,
    @field:Schema(description = "Categoria de receita ativa do mesmo perfil")
    val categoryId: UUID?,
    @field:Schema(description = "Receita fixa, que se repete todo mês; sem o campo, a alteração mantém o que já existe")
    val recurring: Boolean? = null,
    @field:Schema(
        description = "Só na alteração de uma receita fixa (com recurring verdadeiro): THIS muda apenas este " +
            "lançamento; THIS_AND_FOLLOWING muda este, a fixa (meses ainda não abertos) e os lançamentos " +
            "seguintes já gerados. Meses anteriores nunca mudam. Ausente equivale a THIS_AND_FOLLOWING.",
    )
    val recurringScope: RecurringScope? = null,
) {
    fun toDetails() = IncomeDetails(
        description!!.trim(),
        amountCents!!,
        date!!,
        referenceMonth ?: YearMonth.from(date),
        categoryId,
        recurring,
        recurringScope,
    )
}

@Schema(name = "Income")
data class IncomeResponse(
    val id: UUID,
    val description: String,
    @field:Schema(description = "Valor da receita em centavos") val amountCents: Long,
    val date: LocalDate,
    val referenceMonth: YearMonth,
    val categoryId: UUID?,
    @field:Schema(description = "Receita fixa, que se repete todo mês") val recurring: Boolean,
    val createdAt: Instant,
) {
    companion object {
        fun from(income: Income) = IncomeResponse(
            income.id,
            income.description,
            income.amountCents,
            income.date,
            income.referenceMonth,
            income.categoryId,
            income.recurringIncomeId != null,
            income.createdAt,
        )
    }
}

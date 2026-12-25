package app.spendly.api.category.web

import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.category.domain.Category
import app.spendly.api.category.domain.CategoryDetails
import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.service.CategoryChange
import app.spendly.api.category.service.CategoryComparison
import app.spendly.api.category.service.CategorySpending
import app.spendly.api.category.service.ChangeTrend
import app.spendly.api.category.service.LimitStatus
import app.spendly.api.category.service.LimitUsage
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Pattern
import jakarta.validation.constraints.PositiveOrZero
import jakarta.validation.constraints.Size
import java.time.YearMonth
import java.util.UUID

private const val COLOR_PATTERN = "^#[0-9A-Fa-f]{6}$"
private const val ICON_PATTERN = "^[a-z0-9_]{1,50}$"
private const val ICON_DESCRIPTION = "Nome de um ícone do Material Symbols, como home ou restaurant"

data class CategoryRequest(
    @field:NotBlank @field:Size(max = 50) val name: String?,
    @field:NotNull @field:Pattern(regexp = COLOR_PATTERN, message = "deve ser uma cor no formato #RRGGBB")
    @field:Schema(example = "#5275D8")
    val color: String?,
    @field:NotNull @field:Pattern(regexp = ICON_PATTERN, message = "deve ter só letras minúsculas, números e _")
    @field:Schema(description = ICON_DESCRIPTION, example = "home")
    val icon: String?,
    @field:Schema(description = "Grupo 50/30/20; obrigatório em categorias de despesa e ignorado nas de receita")
    val budgetGroup: BudgetGroup?,
    @field:Schema(description = "Tipo da categoria; sem ele, é de despesa. Não muda depois de criada")
    val kind: CategoryKind?,
    @field:PositiveOrZero
    @field:Schema(
        description = "Limite de gasto mensal em centavos, só em categoria de despesa. Na criação, ausente ou 0 " +
            "deixa sem limite; na edição, ausente mantém o limite atual e 0 o remove",
    )
    val monthlyLimitCents: Long? = null,
) {
    fun toDetails(existingKind: CategoryKind? = null, existingLimitCents: Long? = null): CategoryDetails {
        if (existingKind != null && kind != null && kind != existingKind) throw ApiException(ErrorCode.VALIDATION_FAILED)
        val resolvedKind = existingKind ?: kind ?: CategoryKind.EXPENSE
        val group = when (resolvedKind) {
            CategoryKind.INCOME -> BudgetGroup.UNCLASSIFIED
            CategoryKind.EXPENSE -> budgetGroup ?: throw ApiException(ErrorCode.VALIDATION_FAILED)
        }
        val limit = (monthlyLimitCents ?: existingLimitCents)?.takeIf { it > 0 && resolvedKind == CategoryKind.EXPENSE }
        return CategoryDetails.normalized(name!!, color!!, icon!!, group, resolvedKind, limit)
    }
}

@Schema(name = "CategorySpending")
data class CategorySpendingResponse(
    val category: CategoryResponse,
    @field:Schema(description = "Soma das parcelas da categoria que vencem no mês, em centavos") val totalCents: Long,
    @field:Schema(description = "Uso do limite mensal; ausente quando a categoria não tem limite") val limit: CategoryLimitResponse?,
) {
    companion object {
        fun from(spending: CategorySpending) = CategorySpendingResponse(
            CategoryResponse.from(spending.category),
            spending.totalCents,
            spending.limit?.let(CategoryLimitResponse::from),
        )
    }
}

@Schema(name = "CategoryLimit")
data class CategoryLimitResponse(
    @field:Schema(description = "Limite mensal em centavos") val limitCents: Long,
    @field:Schema(description = "Parte do limite usada em pontos-base (10000 = 100%)") val usedBasisPoints: Long,
    @field:Schema(description = "Limite menos gasto em centavos; negativo quando estourou")
    val remainingCents: Long,
    @field:Schema(description = "ON_TRACK até 80% usado, NEAR_LIMIT de 80% a 100%, EXCEEDED acima do limite")
    val status: LimitStatus,
) {
    companion object {
        fun from(usage: LimitUsage) =
            CategoryLimitResponse(usage.limitCents, usage.usedBasisPoints, usage.remainingCents, usage.status)
    }
}

@Schema(name = "Category")
data class CategoryResponse(
    val id: UUID,
    val name: String,
    @field:Schema(example = "#5275D8") val color: String,
    @field:Schema(description = ICON_DESCRIPTION, example = "home") val icon: String,
    val budgetGroup: BudgetGroup,
    val kind: CategoryKind,
    val archived: Boolean,
    @field:Schema(description = "Limite de gasto mensal em centavos; ausente se a categoria não tem limite")
    val monthlyLimitCents: Long?,
) {
    companion object {
        fun from(category: Category) = CategoryResponse(
            category.id,
            category.name,
            category.color,
            category.icon,
            category.budgetGroup,
            category.kind,
            category.isArchived,
            category.monthlyLimitCents,
        )
    }
}

@Schema(name = "CategoryChange")
data class CategoryChangeResponse(
    val category: CategoryResponse,
    @field:Schema(description = "Soma das parcelas da categoria que vencem no mês, em centavos") val totalCents: Long,
    @field:Schema(description = "Mesma soma no mês anterior, em centavos") val previousTotalCents: Long,
    @field:Schema(description = "Mês menos mês anterior, em centavos; negativo quando o gasto caiu") val differenceCents: Long,
    @field:Schema(
        description = "Variação sobre o mês anterior em pontos-base (10000 = 100%); ausente quando o mês anterior não teve gasto",
        nullable = true,
    )
    val changeBasisPoints: Long?,
    @field:Schema(description = "UP, DOWN, SAME, NEW (sem gasto no mês anterior) ou NONE (sem gasto no mês)")
    val trend: ChangeTrend,
) {
    companion object {
        fun from(change: CategoryChange) = CategoryChangeResponse(
            CategoryResponse.from(change.category),
            change.totalCents,
            change.previousTotalCents,
            change.differenceCents,
            change.changeBasisPoints,
            change.trend,
        )
    }
}

@Schema(name = "CategoryComparison")
data class CategoryComparisonResponse(
    val month: YearMonth,
    val previousMonth: YearMonth,
    val totalCents: Long,
    val previousTotalCents: Long,
    val differenceCents: Long,
    @field:Schema(description = "Variação do total em pontos-base; ausente sem gasto no mês anterior", nullable = true)
    val changeBasisPoints: Long?,
    @field:Schema(description = "Categorias com gasto em algum dos dois meses, pela maior diferença absoluta")
    val items: List<CategoryChangeResponse>,
    @field:Schema(description = "Maior alta em reais entre categorias que já tinham gasto no mês anterior", nullable = true)
    val biggestIncrease: CategoryChangeResponse?,
    @field:Schema(description = "Maior queda em reais entre categorias que já tinham gasto no mês anterior", nullable = true)
    val biggestDecrease: CategoryChangeResponse?,
) {
    companion object {
        fun from(comparison: CategoryComparison) = CategoryComparisonResponse(
            comparison.month,
            comparison.previousMonth,
            comparison.totalCents,
            comparison.previousTotalCents,
            comparison.differenceCents,
            comparison.changeBasisPoints,
            comparison.items.map(CategoryChangeResponse::from),
            comparison.biggestIncrease?.let(CategoryChangeResponse::from),
            comparison.biggestDecrease?.let(CategoryChangeResponse::from),
        )
    }
}

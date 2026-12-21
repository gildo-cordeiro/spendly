package app.spendly.api.category.web

import app.spendly.api.category.domain.BudgetGroup
import app.spendly.api.category.domain.Category
import app.spendly.api.category.domain.CategoryDetails
import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.service.CategorySpending
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import jakarta.validation.constraints.Pattern
import jakarta.validation.constraints.Size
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
) {
    fun toDetails(existingKind: CategoryKind? = null): CategoryDetails {
        if (existingKind != null && kind != null && kind != existingKind) throw ApiException(ErrorCode.VALIDATION_FAILED)
        val resolvedKind = existingKind ?: kind ?: CategoryKind.EXPENSE
        val group = when (resolvedKind) {
            CategoryKind.INCOME -> BudgetGroup.UNCLASSIFIED
            CategoryKind.EXPENSE -> budgetGroup ?: throw ApiException(ErrorCode.VALIDATION_FAILED)
        }
        return CategoryDetails.normalized(name!!, color!!, icon!!, group, resolvedKind)
    }
}

@Schema(name = "CategorySpending")
data class CategorySpendingResponse(
    val category: CategoryResponse,
    @field:Schema(description = "Soma das parcelas da categoria que vencem no mês, em centavos") val totalCents: Long,
) {
    companion object {
        fun from(spending: CategorySpending) =
            CategorySpendingResponse(CategoryResponse.from(spending.category), spending.totalCents)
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
        )
    }
}

package app.spendly.api.category.web

import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.service.CategoryService
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.web.ActiveOwnership
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.time.YearMonth
import java.util.UUID
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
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
@RequestMapping("/categories")
@Tag(name = "categories")
@SecurityRequirement(name = "bearerAuth")
internal class CategoryController(
    private val categories: CategoryService,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "listCategories", summary = "Lista as categorias do perfil ativo, em ordem alfabética")
    fun list(
        @ActiveOwnership owner: Ownership,
        @RequestParam(defaultValue = "false") includeArchived: Boolean,
        @RequestParam(defaultValue = "EXPENSE") kind: CategoryKind,
    ): List<CategoryResponse> =
        categories.list(owner, includeArchived, kind).map(CategoryResponse::from)

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "createCategory",
        summary = "Cria uma categoria",
        description = "O nome não pode repetir o de outra categoria ativa do mesmo perfil (CATEGORY_NAME_TAKEN).",
    )
    fun create(
        @ActiveOwnership owner: Ownership,
        @Valid @RequestBody request: CategoryRequest,
    ): CategoryResponse =
        CategoryResponse.from(categories.create(owner, request.toDetails()))

    @GetMapping(path = ["/spending"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listCategorySpending",
        summary = "Total gasto por categoria no mês",
        description = "Só categorias com despesas do perfil ativo no mês, da maior para a menor. " +
            "Soma as parcelas que vencem no mês.",
    )
    fun spending(
        @ActiveOwnership owner: Ownership,
        @RequestParam month: YearMonth,
    ): List<CategorySpendingResponse> =
        categories.spending(owner, month).map(CategorySpendingResponse::from)

    @GetMapping(path = ["/comparison"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "getCategoryComparison",
        summary = "Compara o gasto por categoria com o mês anterior",
        description = "Categorias do perfil ativo com gasto no mês ou no anterior, pela maior diferença em reais. " +
            "Soma as parcelas que vencem em cada mês.",
    )
    fun comparison(
        @ActiveOwnership owner: Ownership,
        @RequestParam month: YearMonth,
    ): CategoryComparisonResponse =
        CategoryComparisonResponse.from(categories.comparison(owner, month))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getCategory", summary = "Devolve uma categoria do perfil ativo")
    fun get(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): CategoryResponse = CategoryResponse.from(categories.get(owner, id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updateCategory", summary = "Altera nome, cor, ícone e grupo 50/30/20", description = "O tipo da categoria não muda; categorias de receita ignoram o grupo.")
    fun update(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @Valid @RequestBody request: CategoryRequest,
    ): CategoryResponse {
        val current = categories.get(owner, id)
        val details = request.toDetails(existingKind = current.kind, existingLimitCents = current.monthlyLimitCents)
        return CategoryResponse.from(categories.update(owner, id, details))
    }

    @PostMapping(path = ["/{id}/archive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "archiveCategory",
        summary = "Arquiva a categoria",
        description = "Some da lista padrão e de novas despesas, mas o histórico continua ligado a ela.",
    )
    fun archive(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): CategoryResponse = CategoryResponse.from(categories.archive(owner, id))

    @PostMapping(path = ["/{id}/unarchive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "unarchiveCategory", summary = "Reativa uma categoria arquivada")
    fun unarchive(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): CategoryResponse = CategoryResponse.from(categories.unarchive(owner, id))

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "deleteCategory",
        summary = "Exclui a categoria",
        description = "Com despesas, responde CATEGORY_IN_USE, a menos que moveExpensesTo indique outra " +
            "categoria ativa para receber as despesas. Para manter o histórico na categoria, arquive.",
    )
    fun delete(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @RequestParam(required = false) moveExpensesTo: UUID?,
    ) {
        categories.delete(owner, id, moveExpensesTo)
    }
}

package app.spendly.api.category.web

import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.category.service.CategoryService
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.ProfileResolver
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
@RequestMapping("/categories")
@Tag(name = "categories")
@SecurityRequirement(name = "bearerAuth")
internal class CategoryController(
    private val categories: CategoryService,
    private val profiles: ProfileResolver,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "listCategories", summary = "Lista as categorias do perfil ativo, em ordem alfabética")
    fun list(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam(defaultValue = "false") includeArchived: Boolean,
        @RequestParam(defaultValue = "EXPENSE") kind: CategoryKind,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): List<CategoryResponse> =
        categories.list(profiles.resolve(jwt.userId, profile), includeArchived, kind).map(CategoryResponse::from)

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "createCategory",
        summary = "Cria uma categoria",
        description = "O nome não pode repetir o de outra categoria ativa do mesmo perfil (CATEGORY_NAME_TAKEN).",
    )
    fun create(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
        @Valid @RequestBody request: CategoryRequest,
    ): CategoryResponse =
        CategoryResponse.from(categories.create(profiles.resolve(jwt.userId, profile), request.toDetails()))

    @GetMapping(path = ["/spending"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listCategorySpending",
        summary = "Total gasto por categoria no mês",
        description = "Só categorias com despesas do perfil ativo no mês, da maior para a menor. " +
            "Soma as parcelas que vencem no mês.",
    )
    fun spending(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam month: YearMonth,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): List<CategorySpendingResponse> =
        categories.spending(profiles.resolve(jwt.userId, profile), month).map(CategorySpendingResponse::from)

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getCategory", summary = "Devolve uma categoria do perfil ativo")
    fun get(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): CategoryResponse = CategoryResponse.from(categories.get(profiles.resolve(jwt.userId, profile), id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updateCategory", summary = "Altera nome, cor, ícone e grupo 50/30/20", description = "O tipo da categoria não muda; categorias de receita ignoram o grupo.")
    fun update(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
        @Valid @RequestBody request: CategoryRequest,
    ): CategoryResponse {
        val owner = profiles.resolve(jwt.userId, profile)
        val details = request.toDetails(existingKind = categories.get(owner, id).kind)
        return CategoryResponse.from(categories.update(owner, id, details))
    }

    @PostMapping(path = ["/{id}/archive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "archiveCategory",
        summary = "Arquiva a categoria",
        description = "Some da lista padrão e de novas despesas, mas o histórico continua ligado a ela.",
    )
    fun archive(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): CategoryResponse = CategoryResponse.from(categories.archive(profiles.resolve(jwt.userId, profile), id))

    @PostMapping(path = ["/{id}/unarchive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "unarchiveCategory", summary = "Reativa uma categoria arquivada")
    fun unarchive(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): CategoryResponse = CategoryResponse.from(categories.unarchive(profiles.resolve(jwt.userId, profile), id))

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "deleteCategory",
        summary = "Exclui a categoria",
        description = "Com despesas, responde CATEGORY_IN_USE, a menos que moveExpensesTo indique outra " +
            "categoria ativa para receber as despesas. Para manter o histórico na categoria, arquive.",
    )
    fun delete(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(required = false) moveExpensesTo: UUID?,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ) {
        categories.delete(profiles.resolve(jwt.userId, profile), id, moveExpensesTo)
    }
}

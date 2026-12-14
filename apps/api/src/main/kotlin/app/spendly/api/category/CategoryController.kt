package app.spendly.api.category

import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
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
internal class CategoryController(private val categories: CategoryService) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "listCategories", summary = "Lista as categorias do usuário, em ordem alfabética")
    fun list(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam(defaultValue = "false") includeArchived: Boolean,
    ): List<CategoryResponse> = categories.list(jwt.userId, includeArchived).map(CategoryResponse::from)

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "createCategory",
        summary = "Cria uma categoria",
        description = "O nome não pode repetir o de outra categoria ativa do usuário (CATEGORY_NAME_TAKEN).",
    )
    fun create(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: CategoryRequest): CategoryResponse =
        CategoryResponse.from(categories.create(jwt.userId, request.toDetails()))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getCategory", summary = "Devolve uma categoria do usuário")
    fun get(@AuthenticationPrincipal jwt: Jwt, @PathVariable id: UUID): CategoryResponse =
        CategoryResponse.from(categories.get(jwt.userId, id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "updateCategory", summary = "Altera nome, cor, ícone e grupo 50/30/20")
    fun update(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @Valid @RequestBody request: CategoryRequest,
    ): CategoryResponse = CategoryResponse.from(categories.update(jwt.userId, id, request.toDetails()))

    @PostMapping(path = ["/{id}/archive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "archiveCategory",
        summary = "Arquiva a categoria",
        description = "Some da lista padrão e de novas despesas, mas o histórico continua ligado a ela.",
    )
    fun archive(@AuthenticationPrincipal jwt: Jwt, @PathVariable id: UUID): CategoryResponse =
        CategoryResponse.from(categories.archive(jwt.userId, id))

    @PostMapping(path = ["/{id}/unarchive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "unarchiveCategory", summary = "Reativa uma categoria arquivada")
    fun unarchive(@AuthenticationPrincipal jwt: Jwt, @PathVariable id: UUID): CategoryResponse =
        CategoryResponse.from(categories.unarchive(jwt.userId, id))

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(
        operationId = "deleteCategory",
        summary = "Exclui a categoria",
        description = "Categoria com despesas não poderá ser excluída quando as despesas existirem; use o arquivamento.",
    )
    fun delete(@AuthenticationPrincipal jwt: Jwt, @PathVariable id: UUID) {
        categories.delete(jwt.userId, id)
    }

    private val Jwt.userId: UUID
        get() = UUID.fromString(subject)
}

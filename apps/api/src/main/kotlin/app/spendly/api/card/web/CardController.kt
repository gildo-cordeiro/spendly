package app.spendly.api.card.web

import app.spendly.api.card.service.CardService
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.ProfileResolver
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.util.UUID
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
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
@RequestMapping("/cards")
@Tag(name = "cards")
@SecurityRequirement(name = "bearerAuth")
internal class CardController(
    private val cards: CardService,
    private val profiles: ProfileResolver,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "listCards", summary = "Lista os cartões do perfil ativo, em ordem alfabética")
    fun list(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam(defaultValue = "false") includeArchived: Boolean,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): List<CardResponse> =
        cards.list(profiles.resolve(jwt.userId, profile), includeArchived).map(CardResponse::from)

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "createCard",
        summary = "Cadastra um cartão",
        description = "O nome não pode repetir o de outro cartão ativo do mesmo perfil (CARD_NAME_TAKEN).",
    )
    fun create(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
        @Valid @RequestBody request: CardRequest,
    ): CardResponse = CardResponse.from(cards.create(profiles.resolve(jwt.userId, profile), request.toDetails()))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getCard", summary = "Devolve um cartão do perfil ativo")
    fun get(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): CardResponse = CardResponse.from(cards.get(profiles.resolve(jwt.userId, profile), id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "updateCard",
        summary = "Altera um cartão",
        description = "Mudar fechamento ou vencimento vale só para compras novas ou refeitas; as parcelas já " +
            "geradas mantêm suas datas.",
    )
    fun update(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
        @Valid @RequestBody request: CardRequest,
    ): CardResponse = CardResponse.from(cards.update(profiles.resolve(jwt.userId, profile), id, request.toDetails()))

    @PostMapping(path = ["/{id}/archive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "archiveCard",
        summary = "Arquiva o cartão",
        description = "Some da lista padrão e de novas despesas, mas o histórico continua ligado a ele.",
    )
    fun archive(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): CardResponse = CardResponse.from(cards.archive(profiles.resolve(jwt.userId, profile), id))

    @PostMapping(path = ["/{id}/unarchive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "unarchiveCard", summary = "Reativa um cartão arquivado")
    fun unarchive(
        @AuthenticationPrincipal jwt: Jwt,
        @PathVariable id: UUID,
        @RequestParam(defaultValue = "PERSONAL") profile: Profile,
    ): CardResponse = CardResponse.from(cards.unarchive(profiles.resolve(jwt.userId, profile), id))
}

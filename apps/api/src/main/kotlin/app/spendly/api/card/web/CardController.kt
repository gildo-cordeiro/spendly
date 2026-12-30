package app.spendly.api.card.web

import app.spendly.api.card.service.CardInvoiceService
import app.spendly.api.card.service.CardService
import app.spendly.api.config.UserTimeZone
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.web.ActiveOwnership
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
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
    private val invoices: CardInvoiceService,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "listCards", summary = "Lista os cartões do perfil ativo, em ordem alfabética")
    fun list(
        @ActiveOwnership owner: Ownership,
        @RequestParam(defaultValue = "false") includeArchived: Boolean,
    ): List<CardResponse> =
        cards.list(owner, includeArchived).map(CardResponse::from)

    @GetMapping(path = ["/invoices"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "listCardInvoices",
        summary = "Lista as faturas dos cartões ativos do perfil ativo",
        description = "Traz as faturas com vencimento até o próximo vencimento de cada cartão que ainda têm parcela " +
            "pendente (as atrasadas inclusive) e as pagas desde o mês passado, para poder desfazer. O mês " +
            "da fatura é o do vencimento das parcelas; o valor é a soma delas. Ordem: cartão e mês.",
    )
    fun listInvoices(@ActiveOwnership owner: Ownership): List<CardInvoiceSummaryResponse> =
        invoices.list(owner, LocalDate.now(UserTimeZone.zone)).map(CardInvoiceSummaryResponse::from)

    @GetMapping(path = ["/{id}/invoices/{month}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "getCardInvoice",
        summary = "Devolve a fatura de um cartão em um mês, com as compras",
        description = "A fatura é identificada pelo mês de vencimento (AAAA-MM) e vale para qualquer mês, " +
            "também sem compras. Cada compra traz a parcela que cai nela. Cartão arquivado também responde.",
    )
    fun getInvoice(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @PathVariable month: YearMonth,
    ): CardInvoiceDetailResponse =
        CardInvoiceDetailResponse.from(invoices.detail(owner, id, month, LocalDate.now(UserTimeZone.zone)))

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "createCard",
        summary = "Cadastra um cartão",
        description = "O nome não pode repetir o de outro cartão ativo do mesmo perfil (CARD_NAME_TAKEN).",
    )
    fun create(
        @ActiveOwnership owner: Ownership,
        @Valid @RequestBody request: CardRequest,
    ): CardResponse = CardResponse.from(cards.create(owner, request.toDetails()))

    @GetMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "getCard", summary = "Devolve um cartão do perfil ativo")
    fun get(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): CardResponse = CardResponse.from(cards.get(owner, id))

    @PutMapping(path = ["/{id}"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "updateCard",
        summary = "Altera um cartão",
        description = "Mudar fechamento ou vencimento vale só para compras novas ou refeitas; as parcelas já " +
            "geradas mantêm suas datas.",
    )
    fun update(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @Valid @RequestBody request: CardRequest,
    ): CardResponse = CardResponse.from(cards.update(owner, id, request.toDetails()))

    @PostMapping(path = ["/{id}/archive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "archiveCard",
        summary = "Arquiva o cartão",
        description = "Some da lista padrão e de novas despesas, mas o histórico continua ligado a ele.",
    )
    fun archive(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): CardResponse = CardResponse.from(cards.archive(owner, id))

    @PostMapping(path = ["/{id}/unarchive"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "unarchiveCard", summary = "Reativa um cartão arquivado")
    fun unarchive(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
    ): CardResponse = CardResponse.from(cards.unarchive(owner, id))

    @PostMapping(path = ["/{id}/invoices/{month}/pay"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "payCardInvoice",
        summary = "Marca como pagas as parcelas do cartão que vencem no mês da fatura",
        description = "A fatura é identificada pelo mês de vencimento (AAAA-MM). Parcelas que já estavam pagas " +
            "ficam como estão; installmentCount é quantas parcelas passaram a pagas (0 se nenhuma).",
    )
    fun payInvoice(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @PathVariable month: YearMonth,
    ): CardInvoiceResponse = CardInvoiceResponse(id, month, invoices.setPaid(owner, id, month, paid = true))

    @PostMapping(path = ["/{id}/invoices/{month}/unpay"], produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "unpayCardInvoice",
        summary = "Desfaz o pagamento da fatura do mês",
        description = "Volta para pendente só as parcelas que o pagamento da fatura marcou; as que já estavam " +
            "pagas antes continuam pagas. installmentCount é quantas voltaram a pendentes.",
    )
    fun unpayInvoice(
        @ActiveOwnership owner: Ownership,
        @PathVariable id: UUID,
        @PathVariable month: YearMonth,
    ): CardInvoiceResponse = CardInvoiceResponse(id, month, invoices.setPaid(owner, id, month, paid = false))
}

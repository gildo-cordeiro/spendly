package app.spendly.api.sharedaccount.web

import app.spendly.api.sharedaccount.service.SharedAccountInvitationService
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
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/shared-account/invitations")
@Tag(name = "shared-account")
@SecurityRequirement(name = "bearerAuth")
internal class InvitationController(private val invitations: SharedAccountInvitationService) {

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(
        operationId = "inviteToSharedAccount",
        summary = "Convida uma pessoa por e-mail para a conta compartilhada",
        description = "A resposta é a mesma exista ou não conta com o e-mail. Um novo convite cancela o pendente. " +
            "Respostas: SHARED_ACCOUNT_FULL (já são duas pessoas) e INVITATION_TOO_SOON.",
    )
    fun invite(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: InvitationRequest): InvitationResponse =
        InvitationResponse.from(invitations.invite(jwt.userId, request.email!!))

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(operationId = "listSharedAccountInvitations", summary = "Lista os convites pendentes da conta")
    fun pending(@AuthenticationPrincipal jwt: Jwt): List<InvitationResponse> =
        invitations.pending(jwt.userId).map(InvitationResponse::from)

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "cancelSharedAccountInvitation", summary = "Cancela um convite pendente")
    fun cancel(@AuthenticationPrincipal jwt: Jwt, @PathVariable id: UUID) {
        invitations.cancel(jwt.userId, id)
    }

    @PostMapping("/inspect", produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "inspectSharedAccountInvitation",
        summary = "Mostra quem convidou e para qual conta, antes de aceitar",
        description = "Só funciona para quem está logado com o e-mail convidado; senão, INVALID_INVITATION.",
    )
    fun inspect(
        @AuthenticationPrincipal jwt: Jwt,
        @Valid @RequestBody request: InvitationTokenRequest,
    ): InvitationPreviewResponse =
        InvitationPreviewResponse.from(invitations.inspect(jwt.userId, request.token!!))

    @PostMapping("/accept", produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "acceptSharedAccountInvitation",
        summary = "Aceita o convite e entra na conta compartilhada",
        description = "Exige login com o e-mail convidado. Respostas: INVALID_INVITATION, " +
            "ALREADY_IN_SHARED_ACCOUNT e SHARED_ACCOUNT_FULL.",
    )
    fun accept(
        @AuthenticationPrincipal jwt: Jwt,
        @Valid @RequestBody request: InvitationTokenRequest,
    ): SharedAccountResponse = SharedAccountResponse.from(invitations.accept(jwt.userId, request.token!!))

    @PostMapping("/decline")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(operationId = "declineSharedAccountInvitation", summary = "Recusa o convite")
    fun decline(@AuthenticationPrincipal jwt: Jwt, @Valid @RequestBody request: InvitationTokenRequest) {
        invitations.decline(jwt.userId, request.token!!)
    }
}

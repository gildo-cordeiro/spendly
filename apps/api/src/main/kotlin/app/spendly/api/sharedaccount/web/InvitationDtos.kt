package app.spendly.api.sharedaccount.web

import app.spendly.api.sharedaccount.domain.InvitationStatus
import app.spendly.api.sharedaccount.domain.SharedAccountInvitation
import app.spendly.api.sharedaccount.service.InvitationPreview
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.Email
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.Size
import java.time.Instant
import java.util.UUID

data class InvitationRequest(
    @field:NotBlank @field:Email @field:Size(max = 254)
    @field:Schema(description = "E-mail da pessoa convidada", example = "parceira@example.com")
    val email: String?,
)

data class InvitationTokenRequest(
    @field:NotBlank @field:Size(max = 200)
    @field:Schema(description = "Código do convite recebido por e-mail")
    val token: String?,
)

@Schema(name = "SharedAccountInvitation")
data class InvitationResponse(
    val id: UUID,
    val email: String,
    val status: InvitationStatus,
    val createdAt: Instant,
    val expiresAt: Instant,
) {
    companion object {
        fun from(invitation: SharedAccountInvitation) = InvitationResponse(
            invitation.id,
            invitation.email,
            invitation.status,
            invitation.createdAt,
            invitation.expiresAt,
        )
    }
}

@Schema(name = "InvitationPreview")
data class InvitationPreviewResponse(
    val accountName: String,
    val invitedByName: String,
    val expiresAt: Instant,
) {
    companion object {
        fun from(preview: InvitationPreview) =
            InvitationPreviewResponse(preview.accountName, preview.invitedByName, preview.expiresAt)
    }
}

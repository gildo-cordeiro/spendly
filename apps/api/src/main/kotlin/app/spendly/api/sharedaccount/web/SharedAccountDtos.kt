package app.spendly.api.sharedaccount.web

import app.spendly.api.sharedaccount.domain.SharedAccountRole
import app.spendly.api.sharedaccount.service.SharedAccountMemberView
import app.spendly.api.sharedaccount.service.SharedAccountView
import io.swagger.v3.oas.annotations.media.Schema
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.Size
import java.time.Instant
import java.util.UUID

data class SharedAccountRequest(
    @field:NotBlank @field:Size(max = 60)
    @field:Schema(description = "Nome da conta compartilhada", example = "Casa")
    val name: String?,
)

@Schema(name = "SharedAccountMember")
data class SharedAccountMemberResponse(
    val userId: UUID,
    val name: String,
    val role: SharedAccountRole,
    val joinedAt: Instant,
) {
    companion object {
        fun from(view: SharedAccountMemberView) =
            SharedAccountMemberResponse(view.user.id, view.user.name, view.member.role, view.member.joinedAt)
    }
}

@Schema(name = "SharedAccount")
data class SharedAccountResponse(
    val id: UUID,
    val name: String,
    val createdAt: Instant,
    val members: List<SharedAccountMemberResponse>,
) {
    companion object {
        fun from(view: SharedAccountView) = SharedAccountResponse(
            view.account.id,
            view.account.name,
            view.account.createdAt,
            view.members.map(SharedAccountMemberResponse::from),
        )
    }
}

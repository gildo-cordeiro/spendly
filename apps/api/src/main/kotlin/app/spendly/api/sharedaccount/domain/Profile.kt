package app.spendly.api.sharedaccount.domain

import io.swagger.v3.oas.annotations.media.Schema
import java.util.UUID

@Schema(description = "Perfil ativo: o pessoal do usuário ou o do casal (conta compartilhada)")
enum class Profile { PERSONAL, COUPLE }

private val NO_ACCOUNT: UUID = UUID(0, 0)

/** Dono dos registros de um perfil: o usuário (pessoal) ou a conta compartilhada (casal). */
data class Ownership(val userId: UUID, val sharedAccountId: UUID?) {

    val personal: Boolean get() = sharedAccountId == null

    val profile: Profile get() = if (personal) Profile.PERSONAL else Profile.COUPLE

    val accountKey: UUID get() = sharedAccountId ?: NO_ACCOUNT

    companion object {
        fun personal(userId: UUID) = Ownership(userId, null)
    }
}

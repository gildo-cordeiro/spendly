package app.spendly.api.user.web

import app.spendly.api.user.domain.User
import io.swagger.v3.oas.annotations.media.Schema
import java.util.UUID

@Schema(name = "User")
data class UserResponse(val id: UUID, val name: String, val email: String, val emailVerified: Boolean) {

    companion object {
        fun from(user: User) = UserResponse(user.id, user.name, user.email, user.isEmailVerified)
    }
}

package app.spendly.api.mcp

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.service.ProfileResolver
import app.spendly.api.user.web.userId
import org.springframework.security.core.context.SecurityContextHolder
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.stereotype.Component

@Component
internal class McpOwnership(private val profiles: ProfileResolver) {

    fun resolve(profile: Profile?): Ownership {
        val chosen = profile ?: throw ApiException(ErrorCode.VALIDATION_FAILED, "Informe o perfil: PERSONAL ou COUPLE.")
        return profiles.resolve(currentUserId(), chosen)
    }

    fun currentUserId(): java.util.UUID {
        val jwt = SecurityContextHolder.getContext().authentication?.principal as? Jwt
            ?: throw ApiException(ErrorCode.UNAUTHORIZED)
        return jwt.userId
    }
}

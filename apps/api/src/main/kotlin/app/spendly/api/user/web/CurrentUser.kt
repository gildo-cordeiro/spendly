package app.spendly.api.user.web

import java.util.UUID
import org.springframework.security.oauth2.jwt.Jwt

val Jwt.userId: UUID
    get() = UUID.fromString(subject)

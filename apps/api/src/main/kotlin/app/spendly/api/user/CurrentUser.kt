package app.spendly.api.user

import java.util.UUID
import org.springframework.security.oauth2.jwt.Jwt

val Jwt.userId: UUID
    get() = UUID.fromString(subject)

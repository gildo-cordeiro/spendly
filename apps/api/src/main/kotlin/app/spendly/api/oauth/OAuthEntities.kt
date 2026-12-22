package app.spendly.api.oauth

import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID
import org.hibernate.annotations.JdbcTypeCode
import org.hibernate.type.SqlTypes

@Entity
@Table(name = "oauth_clients")
internal class OAuthClient(name: String, redirectUris: List<String>, now: Instant) : UuidEntity() {
    @Column(nullable = false)
    var name: String = name
        protected set

    @JdbcTypeCode(SqlTypes.ARRAY)
    @Column(name = "redirect_uris", nullable = false, columnDefinition = "text[]")
    var redirectUris: List<String> = redirectUris
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set
}

@Entity
@Table(name = "oauth_authorization_codes")
internal class OAuthAuthorizationCode(
    codeHash: String,
    clientId: UUID,
    userId: UUID,
    redirectUri: String,
    codeChallenge: String,
    expiresAt: Instant,
    now: Instant,
) : UuidEntity() {
    @Column(name = "code_hash", nullable = false)
    var codeHash: String = codeHash
        protected set

    @Column(name = "client_id", nullable = false)
    var clientId: UUID = clientId
        protected set

    @Column(name = "user_id", nullable = false)
    var userId: UUID = userId
        protected set

    @Column(name = "redirect_uri", nullable = false)
    var redirectUri: String = redirectUri
        protected set

    @Column(name = "code_challenge", nullable = false)
    var codeChallenge: String = codeChallenge
        protected set

    @Column(name = "expires_at", nullable = false)
    var expiresAt: Instant = expiresAt
        protected set

    @Column(name = "used_at")
    var usedAt: Instant? = null
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    fun consume(now: Instant) {
        usedAt = now
    }
}

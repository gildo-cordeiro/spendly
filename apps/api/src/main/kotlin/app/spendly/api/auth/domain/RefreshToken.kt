package app.spendly.api.auth.domain

import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "refresh_tokens")
internal class RefreshToken(
    sessionId: UUID,
    tokenHash: String,
    now: Instant,
    expiresAt: Instant,
) : UuidEntity() {
    @Column(name = "session_id", nullable = false)
    var sessionId: UUID = sessionId
        protected set

    @Column(name = "token_hash", nullable = false)
    var tokenHash: String = tokenHash
        protected set

    @Column(name = "expires_at", nullable = false)
    var expiresAt: Instant = expiresAt
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "used_at")
    var usedAt: Instant? = null
        protected set

    val isUsed: Boolean
        get() = usedAt != null

    fun isExpired(now: Instant): Boolean = !expiresAt.isAfter(now)

    fun markUsed(now: Instant) {
        usedAt = now
    }
}

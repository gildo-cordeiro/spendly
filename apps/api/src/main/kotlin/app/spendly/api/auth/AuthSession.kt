package app.spendly.api.auth

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "auth_sessions")
internal class AuthSession(
    @Column(name = "user_id", nullable = false) val userId: UUID,
    @Column(name = "device_name") val deviceName: String?,
    now: Instant,
) {
    @Id
    val id: UUID = UUID.randomUUID()

    @Column(name = "created_at", nullable = false)
    val createdAt: Instant = now

    @Column(name = "last_used_at", nullable = false)
    var lastUsedAt: Instant = now
        protected set

    @Column(name = "revoked_at")
    var revokedAt: Instant? = null
        protected set

    val isRevoked: Boolean
        get() = revokedAt != null

    fun touch(now: Instant) {
        lastUsedAt = now
    }

    fun revoke(now: Instant) {
        if (revokedAt == null) {
            revokedAt = now
        }
    }
}

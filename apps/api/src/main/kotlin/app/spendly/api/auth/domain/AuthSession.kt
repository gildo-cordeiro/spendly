package app.spendly.api.auth.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "auth_sessions")
internal class AuthSession(
    userId: UUID,
    deviceName: String?,
    now: Instant,
) {
    @Column(name = "user_id", nullable = false)
    var userId: UUID = userId
        protected set

    @Column(name = "device_name")
    var deviceName: String? = deviceName
        protected set

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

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

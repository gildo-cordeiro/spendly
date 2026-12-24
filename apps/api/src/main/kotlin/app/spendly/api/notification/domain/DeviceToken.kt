package app.spendly.api.notification.domain

import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "device_tokens")
class DeviceToken(
    userId: UUID,
    token: String,
    now: Instant,
) : UuidEntity() {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(nullable = false, updatable = false)
    var token: String = token
        protected set

    @Column(name = "registered_at", nullable = false)
    var registeredAt: Instant = now
        protected set

    override fun toString() = "DeviceToken[userId=$userId]"
}

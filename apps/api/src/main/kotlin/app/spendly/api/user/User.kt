package app.spendly.api.user

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "users")
class User(
    @Column(nullable = false) val name: String,
    @Column(nullable = false) val email: String,
    @Column(name = "password_hash", nullable = false) val passwordHash: String,
    now: Instant,
) {
    @Id
    val id: UUID = UUID.randomUUID()

    @Column(name = "email_verified_at")
    var emailVerifiedAt: Instant? = null
        protected set

    @Column(name = "created_at", nullable = false)
    val createdAt: Instant = now

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    val isEmailVerified: Boolean
        get() = emailVerifiedAt != null

    fun markEmailVerified(now: Instant) {
        if (emailVerifiedAt == null) {
            emailVerifiedAt = now
            updatedAt = now
        }
    }
}

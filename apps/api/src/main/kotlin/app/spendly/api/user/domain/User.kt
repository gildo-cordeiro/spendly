package app.spendly.api.user.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "users")
class User(
    name: String,
    email: String,
    passwordHash: String,
    now: Instant,
) {
    @Column(nullable = false)
    var name: String = name
        protected set

    @Column(nullable = false)
    var email: String = email
        protected set

    @Column(name = "password_hash", nullable = false)
    var passwordHash: String = passwordHash
        protected set

    @Column(name = "income_tracking_enabled", nullable = false)
    var incomeTrackingEnabled: Boolean = false
        protected set

    @Enumerated(EnumType.STRING)
    @Column(name = "mascot_character")
    private var mascotCharacter: MascotCharacter? = null

    @Column(name = "mascot_color")
    private var mascotColorHex: String? = null

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "email_verified_at")
    var emailVerifiedAt: Instant? = null
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    val isEmailVerified: Boolean
        get() = emailVerifiedAt != null

    fun changePasswordHash(newHash: String, now: Instant) {
        passwordHash = newHash
        updatedAt = now
    }

    fun changeIncomeTracking(enabled: Boolean, now: Instant) {
        incomeTrackingEnabled = enabled
        updatedAt = now
    }

    val mascot: Mascot?
        get() {
            val character = mascotCharacter ?: return null
            val color = mascotColorHex?.let(MascotColor::fromHex) ?: return null
            return Mascot(character, color)
        }

    fun changeMascot(mascot: Mascot, now: Instant) {
        mascotCharacter = mascot.character
        mascotColorHex = mascot.color.hex
        updatedAt = now
    }

    fun markEmailVerified(now: Instant) {
        if (emailVerifiedAt == null) {
            emailVerifiedAt = now
            updatedAt = now
        }
    }
}

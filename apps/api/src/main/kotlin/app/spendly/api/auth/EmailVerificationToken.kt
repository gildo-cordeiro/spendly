package app.spendly.api.auth

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "email_verification_tokens")
internal class EmailVerificationToken(
    @Column(name = "user_id", nullable = false) val userId: UUID,
    @Column(name = "token_hash", nullable = false) val tokenHash: String,
    now: Instant,
    @Column(name = "expires_at", nullable = false) val expiresAt: Instant,
) {
    @Id
    val id: UUID = UUID.randomUUID()

    @Column(name = "created_at", nullable = false)
    val createdAt: Instant = now

    @Column(name = "used_at")
    var usedAt: Instant? = null
        protected set
}

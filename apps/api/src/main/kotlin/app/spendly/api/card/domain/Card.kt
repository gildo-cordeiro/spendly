package app.spendly.api.card.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "cards")
class Card(
    userId: UUID,
    details: CardDetails,
    now: Instant,
    sharedAccountId: UUID? = null,
) {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(nullable = false)
    var name: String = details.name
        protected set

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    var brand: CardBrand = details.brand
        protected set

    @Column(name = "last_digits")
    var lastDigits: String? = details.lastDigits
        protected set

    @Column(nullable = false)
    var color: String = details.color
        protected set

    @Column(name = "closing_day", nullable = false)
    var closingDay: Int = details.closingDay
        protected set

    @Column(name = "due_day", nullable = false)
    var dueDay: Int = details.dueDay
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
        protected set

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "archived_at")
    var archivedAt: Instant? = null
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    val isArchived: Boolean
        get() = archivedAt != null

    fun update(details: CardDetails, now: Instant) {
        name = details.name
        brand = details.brand
        lastDigits = details.lastDigits
        color = details.color
        closingDay = details.closingDay
        dueDay = details.dueDay
        updatedAt = now
    }

    fun archive(now: Instant) {
        if (archivedAt == null) {
            archivedAt = now
            updatedAt = now
        }
    }

    fun unarchive(now: Instant) {
        if (archivedAt != null) {
            archivedAt = null
            updatedAt = now
        }
    }
}

data class CardDetails(
    val name: String,
    val brand: CardBrand,
    val lastDigits: String?,
    val color: String,
    val closingDay: Int,
    val dueDay: Int,
)

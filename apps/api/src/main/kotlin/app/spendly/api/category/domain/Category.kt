package app.spendly.api.category.domain

import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

@Entity
@Table(name = "categories")
class Category(
    userId: UUID,
    details: CategoryDetails,
    now: Instant,
    sharedAccountId: UUID? = null,
) : UuidEntity() {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(nullable = false)
    var name: String = details.name
        protected set

    @Column(nullable = false)
    var color: String = details.color
        protected set

    @Column(nullable = false)
    var icon: String = details.icon
        protected set

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, updatable = false)
    var kind: CategoryKind = details.kind
        protected set

    @Enumerated(EnumType.STRING)
    @Column(name = "budget_group", nullable = false)
    var budgetGroup: BudgetGroup = details.budgetGroup
        protected set

    @Column(name = "monthly_limit_cents")
    var monthlyLimitCents: Long? = details.monthlyLimitCents
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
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

    fun update(details: CategoryDetails, now: Instant) {
        name = details.name
        color = details.color
        icon = details.icon
        budgetGroup = details.budgetGroup
        monthlyLimitCents = details.monthlyLimitCents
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

data class CategoryDetails(
    val name: String,
    val color: String,
    val icon: String,
    val budgetGroup: BudgetGroup,
    val kind: CategoryKind = CategoryKind.EXPENSE,
    val monthlyLimitCents: Long? = null,
) {

    companion object {
        fun normalized(
            name: String,
            color: String,
            icon: String,
            budgetGroup: BudgetGroup,
            kind: CategoryKind,
            monthlyLimitCents: Long? = null,
        ) = CategoryDetails(name.trim(), color.uppercase(), icon, budgetGroup, kind, monthlyLimitCents)
    }
}

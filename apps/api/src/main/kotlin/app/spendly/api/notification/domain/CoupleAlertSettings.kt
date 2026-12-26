package app.spendly.api.notification.domain

import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.time.Instant
import java.util.UUID

data class CoupleAlertPreferences(
    val enabled: Boolean,
    val expenses: Boolean,
    val incomes: Boolean,
    val invoices: Boolean,
    val showAmount: Boolean,
    val categoryLimits: Boolean = true,
    val reserveYield: Boolean = true,
) {
    companion object {
        val DEFAULT = CoupleAlertPreferences(
            enabled = true,
            expenses = true,
            incomes = true,
            invoices = true,
            showAmount = true,
        )
    }
}

@Entity
@Table(name = "couple_alert_settings")
class CoupleAlertSettings(
    userId: UUID,
    preferences: CoupleAlertPreferences,
    now: Instant,
) : UuidEntity() {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(nullable = false)
    var enabled: Boolean = preferences.enabled
        protected set

    @Column(nullable = false)
    var expenses: Boolean = preferences.expenses
        protected set

    @Column(nullable = false)
    var incomes: Boolean = preferences.incomes
        protected set

    @Column(nullable = false)
    var invoices: Boolean = preferences.invoices
        protected set

    @Column(name = "show_amount", nullable = false)
    var showAmount: Boolean = preferences.showAmount
        protected set

    @Column(name = "category_limits", nullable = false)
    var categoryLimits: Boolean = preferences.categoryLimits
        protected set

    @Column(name = "reserve_yield", nullable = false)
    var reserveYield: Boolean = preferences.reserveYield
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    val preferences: CoupleAlertPreferences
        get() = CoupleAlertPreferences(enabled, expenses, incomes, invoices, showAmount, categoryLimits, reserveYield)

    fun change(preferences: CoupleAlertPreferences, now: Instant) {
        enabled = preferences.enabled
        expenses = preferences.expenses
        incomes = preferences.incomes
        invoices = preferences.invoices
        showAmount = preferences.showAmount
        categoryLimits = preferences.categoryLimits
        reserveYield = preferences.reserveYield
        updatedAt = now
    }
}

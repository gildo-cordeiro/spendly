package app.spendly.api.settlement.domain

import app.spendly.api.config.YearMonthConverter
import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Convert
import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.Id
import jakarta.persistence.PostLoad
import jakarta.persistence.PostPersist
import jakarta.persistence.Table
import jakarta.persistence.Transient
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.domain.Persistable

enum class SplitMode { EQUAL, INCOME, CUSTOM }

@Entity
@Table(name = "settlement_settings")
class SettlementSettings(
    @Id
    @Column(name = "shared_account_id")
    private val sharedAccountId: UUID,
    enabled: Boolean,
    now: Instant,
) : Persistable<UUID> {
    @Column(nullable = false)
    var enabled: Boolean = enabled
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    @Transient
    private var persisted = false

    override fun getId(): UUID = sharedAccountId

    override fun isNew(): Boolean = !persisted

    @PostPersist
    @PostLoad
    fun markPersisted() {
        persisted = true
    }

    fun change(enabled: Boolean, now: Instant) {
        this.enabled = enabled
        updatedAt = now
    }
}

@Entity
@Table(name = "settlement_rules")
class SettlementRule(
    sharedAccountId: UUID,
    effectiveMonth: YearMonth,
    mode: SplitMode,
    customUserId: UUID?,
    customBasisPoints: Int?,
    now: Instant,
) : UuidEntity() {
    @Column(name = "shared_account_id", nullable = false, updatable = false)
    var sharedAccountId: UUID = sharedAccountId
        protected set

    @Convert(converter = YearMonthConverter::class)
    @Column(name = "effective_month", nullable = false, updatable = false)
    var effectiveMonth: YearMonth = effectiveMonth
        protected set

    @Enumerated(EnumType.STRING)
    @Column(name = "split_mode", nullable = false)
    var mode: SplitMode = mode
        protected set

    @Column(name = "custom_user_id")
    var customUserId: UUID? = customUserId
        protected set

    @Column(name = "custom_basis_points")
    var customBasisPoints: Int? = customBasisPoints
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    fun change(mode: SplitMode, customUserId: UUID?, customBasisPoints: Int?) {
        this.mode = mode
        this.customUserId = customUserId
        this.customBasisPoints = customBasisPoints
    }
}

@Entity
@Table(name = "settlement_payments")
class SettlementPayment(
    sharedAccountId: UUID,
    payerId: UUID,
    receiverId: UUID,
    amountCents: Long,
    referenceMonth: YearMonth,
    settledOn: LocalDate,
    note: String?,
    createdBy: UUID,
    now: Instant,
) : UuidEntity() {
    @Column(name = "shared_account_id", nullable = false, updatable = false)
    var sharedAccountId: UUID = sharedAccountId
        protected set

    @Column(name = "payer_id", nullable = false, updatable = false)
    var payerId: UUID = payerId
        protected set

    @Column(name = "receiver_id", nullable = false, updatable = false)
    var receiverId: UUID = receiverId
        protected set

    @Column(name = "amount_cents", nullable = false, updatable = false)
    var amountCents: Long = amountCents
        protected set

    @Convert(converter = YearMonthConverter::class)
    @Column(name = "reference_month", nullable = false, updatable = false)
    var referenceMonth: YearMonth = referenceMonth
        protected set

    @Column(name = "settled_on", nullable = false, updatable = false)
    var settledOn: LocalDate = settledOn
        protected set

    @Column(length = 200, updatable = false)
    var note: String? = note
        protected set

    @Column(name = "created_by", nullable = false, updatable = false)
    var createdBy: UUID = createdBy
        protected set

    @Column(name = "created_at", nullable = false, updatable = false)
    var createdAt: Instant = now
        protected set
}

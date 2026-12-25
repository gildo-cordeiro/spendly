package app.spendly.api.settlement.repository

import app.spendly.api.settlement.domain.SettlementPayment
import app.spendly.api.settlement.domain.SettlementRule
import app.spendly.api.settlement.domain.SettlementSettings
import java.time.YearMonth
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository

interface SettlementSettingsRepository : JpaRepository<SettlementSettings, UUID>

interface SettlementRuleRepository : JpaRepository<SettlementRule, UUID> {

    fun findBySharedAccountIdAndEffectiveMonth(sharedAccountId: UUID, effectiveMonth: YearMonth): SettlementRule?

    fun findFirstBySharedAccountIdAndEffectiveMonthLessThanEqualOrderByEffectiveMonthDesc(
        sharedAccountId: UUID,
        month: YearMonth,
    ): SettlementRule?
}

interface SettlementPaymentRepository : JpaRepository<SettlementPayment, UUID> {

    fun findBySharedAccountIdOrderBySettledOnDescCreatedAtDesc(sharedAccountId: UUID): List<SettlementPayment>

    fun findBySharedAccountIdAndReferenceMonth(sharedAccountId: UUID, referenceMonth: YearMonth): List<SettlementPayment>

    fun findByIdAndSharedAccountId(id: UUID, sharedAccountId: UUID): SettlementPayment?
}

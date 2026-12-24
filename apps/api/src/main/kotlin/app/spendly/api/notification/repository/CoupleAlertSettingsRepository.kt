package app.spendly.api.notification.repository

import app.spendly.api.notification.domain.CoupleAlertSettings
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository

interface CoupleAlertSettingsRepository : JpaRepository<CoupleAlertSettings, UUID> {

    fun findByUserId(userId: UUID): CoupleAlertSettings?

    fun findByUserIdIn(userIds: Collection<UUID>): List<CoupleAlertSettings>
}

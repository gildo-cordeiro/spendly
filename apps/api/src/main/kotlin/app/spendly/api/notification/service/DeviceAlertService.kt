package app.spendly.api.notification.service

import app.spendly.api.notification.domain.CoupleAlertPreferences
import app.spendly.api.notification.domain.CoupleAlertSettings
import app.spendly.api.notification.domain.DeviceToken
import app.spendly.api.notification.repository.CoupleAlertSettingsRepository
import app.spendly.api.notification.repository.DeviceTokenRepository
import java.time.Instant
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class DeviceAlertService(
    private val tokens: DeviceTokenRepository,
    private val settings: CoupleAlertSettingsRepository,
) {

    @Transactional
    fun register(userId: UUID, token: String) {
        tokens.deleteByToken(token)
        tokens.save(DeviceToken(userId, token, Instant.now()))
    }

    @Transactional
    fun unregister(userId: UUID, token: String) {
        tokens.deleteOfUser(userId, token)
    }

    @Transactional(readOnly = true)
    fun preferences(userId: UUID): CoupleAlertPreferences =
        settings.findByUserId(userId)?.preferences ?: CoupleAlertPreferences.DEFAULT

    @Transactional
    fun change(userId: UUID, preferences: CoupleAlertPreferences): CoupleAlertPreferences {
        val now = Instant.now()
        val current = settings.findByUserId(userId)
        if (current == null) {
            settings.save(CoupleAlertSettings(userId, preferences, now))
        } else {
            current.change(preferences, now)
        }
        return preferences
    }
}
